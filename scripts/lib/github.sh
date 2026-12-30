#!/usr/bin/env bash
# GitHub client for mirror-github.sh: one access check and git pushes. Source this file after
# common.sh; do not execute it.
#
# From Gameweaver v0.2.0 (9440d00), scripts/lib/github.sh. What differs: only main and stable can be
# pushed and no tags; the parts for releases and their files are left out; the notes name the docs
# of this repository.
#
# Call `trap github_cleanup EXIT`, then github_init once, then the functions below.
#
# Token: WT_GITHUB_MIRROR_TOKEN from the environment, a classic token that reaches every repository
# of its account, so the library confines what it is used for:
#   - it is never in an argument, a URL, a git remote or the log. curl reads it from a header file
#     in a private temporary directory (0700, file 0600); git gets it from a credential helper that
#     reads the environment. Nothing runs under `set -x`.
#   - the one API request goes to /repos/<GW_GITHUB_REPOSITORY>, over https, and redirects are not
#     followed, so the token never reaches another host.
#   - git runs in a private repository with a configuration of its own: the hooks, remotes, URL
#     rewrites, proxies and helpers of the checkout and the user are not read, tracing is off, and
#     the credential helper answers for the GitHub host only.
#   - only main and stable can be pushed, never with force.
#   - the one fetch from GitLab (github_refetch_branch) runs in the checkout, without the token.
#
# Dry run (GW_DRY_RUN=1 or github_init 1): nothing is sent and no token is needed. Pushes print
# "[dry-run] git push ..." and report success.
#
# Env:
#   WT_GITHUB_MIRROR_TOKEN   the token (not needed in a dry run)
#   GW_GITHUB_REPOSITORY     <owner>/<name> on GitHub
#   GW_REPO                  checkout the refs are read from; default the repository root
#   GW_DRY_RUN               1 prints the calls without sending them
#   GW_GITHUB_TEST_URL       tests only: http://127.0.0.1:<port> of the stub, which then serves the
#                            API (/api) and git; refused in a job that declares an environment, so a
#                            real mirror job cannot be diverted

[[ -z "${GW_GITHUB_LIB_LOADED:-}" ]] || return 0
GW_GITHUB_LIB_LOADED=1

readonly GITHUB_API_VERSION="2022-11-28"
readonly GITHUB_REF_PATTERN='^refs/heads/(main|stable)$'
# shellcheck disable=SC2016 # expanded by the shell git starts for the helper, not here
readonly GITHUB_CREDENTIAL_HELPER='!f() { test "$1" = get || exit 0; printf "username=x-access-token\npassword=%s\n" "$WT_GITHUB_MIRROR_TOKEN"; }; f'

GITHUB_DRY_RUN=0
# https://api.github.com/repos/<owner>/<name>
GITHUB_API=""
GITHUB_GIT_URL=""
GITHUB_PROTO=""
GITHUB_CHECKOUT=""
GITHUB_WORK=""
# Body of the last response (a file in GITHUB_WORK).
GITHUB_BODY=""

# github_init [<dry run 0|1>]: validates the repository and the token, prepares the header file and
# the private git repository.
github_init() {
    [[ $- != *x* ]] || die "shell tracing (set -x) is on: it would print the token"
    GITHUB_DRY_RUN="${1:-${GW_DRY_RUN:-0}}"
    [[ "$GITHUB_DRY_RUN" =~ ^[01]$ ]] || die "GW_DRY_RUN must be 0 or 1"
    require_cmd node
    require_cmd git

    local repository="${GW_GITHUB_REPOSITORY:-}" name git_base
    name="${repository#*/}"
    [[ "$repository" =~ ^[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9._-]+$ && "$name" != . && "$name" != .. && "$name" != *.git ]] ||
        die "GW_GITHUB_REPOSITORY must be <owner>/<name>"
    if [[ -n "${GW_GITHUB_TEST_URL:-}" ]]; then
        [[ "$GW_GITHUB_TEST_URL" =~ ^http://127\.0\.0\.1:[0-9]{1,5}$ ]] ||
            die "GW_GITHUB_TEST_URL must be http://127.0.0.1:<port>; it is for the tests only"
        [[ -z "${CI_ENVIRONMENT_NAME:-}" ]] ||
            die "GW_GITHUB_TEST_URL is set in a job of environment $CI_ENVIRONMENT_NAME; it is for the tests only"
        GITHUB_PROTO="http"
        git_base="$GW_GITHUB_TEST_URL"
        GITHUB_API="$GW_GITHUB_TEST_URL/api/repos/$repository"
    else
        GITHUB_PROTO="https"
        git_base="https://github.com"
        GITHUB_API="https://api.github.com/repos/$repository"
    fi
    GITHUB_GIT_URL="$git_base/$repository.git"
    GITHUB_CHECKOUT="$(cd "${GW_REPO:-$GW_ROOT}" && pwd)" || die "no checkout at ${GW_REPO:-$GW_ROOT}"

    GITHUB_WORK="$(mktemp -d)"
    chmod 0700 "$GITHUB_WORK"
    GITHUB_BODY="$GITHUB_WORK/body"
    github_git_setup "$git_base"
    if [[ "$GITHUB_DRY_RUN" == 1 ]]; then
        log_info "dry run: nothing is sent to GitHub"
        return 0
    fi
    require_cmd curl
    [[ -n "${WT_GITHUB_MIRROR_TOKEN:-}" ]] ||
        die "WT_GITHUB_MIRROR_TOKEN is not set: only jobs of environment github on protected branches get it (docs/pipeline.md#mirror)"
    # A line break or another odd character could inject headers or credential fields.
    [[ "$WT_GITHUB_MIRROR_TOKEN" =~ ^[A-Za-z0-9._~+/=-]+$ ]] || die "WT_GITHUB_MIRROR_TOKEN holds unexpected characters"
    export WT_GITHUB_MIRROR_TOKEN
    (umask 077 && printf 'Authorization: Bearer %s\n' "$WT_GITHUB_MIRROR_TOKEN" >"$GITHUB_WORK/auth")
}

github_cleanup() {
    if [[ -n "$GITHUB_WORK" ]]; then rm -rf "$GITHUB_WORK"; fi
}

# github_check_access: fails unless the token is valid and may push to the repository. Listing the refs
# of a public repository needs no token, so without this an expired one would first be noticed by
# the next push.
github_check_access() {
    if [[ "$GITHUB_DRY_RUN" == 1 ]]; then return 0; fi
    local code rc=0
    : >"$GITHUB_BODY"
    # --disable (first): a .curlrc could add tracing or a proxy.
    code="$(curl --disable --silent --show-error --fail-with-body --globoff --proto "=$GITHUB_PROTO" \
        --connect-timeout 20 --max-time 120 --retry 3 --retry-delay 2 \
        --header "@$GITHUB_WORK/auth" --header "Accept: application/vnd.github+json" \
        --header "X-GitHub-Api-Version: $GITHUB_API_VERSION" \
        --output "$GITHUB_BODY" --write-out '%{http_code}' "$GITHUB_API")" || rc=$?
    # 22 is --fail-with-body reporting an HTTP error; the status and body are still there.
    [[ "$rc" -eq 0 || "$rc" -eq 22 ]] || die "GET $GITHUB_API: no response (curl exit $rc)"
    case "$code" in
        200) ;;
        401) die "GitHub does not accept WT_GITHUB_MIRROR_TOKEN (HTTP 401): it expired or was revoked (docs/pipeline.md#mirror)" ;;
        *) die "reading $GW_GITHUB_REPOSITORY on GitHub: HTTP $code (renamed, or not visible to the token)" ;;
    esac
    node -e 'process.exit(JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).permissions?.push === true ? 0 : 1)' "$GITHUB_BODY" ||
        die "WT_GITHUB_MIRROR_TOKEN may not push to $GW_GITHUB_REPOSITORY (docs/pipeline.md#mirror)"
}

# git with the library's own configuration only.
github_git() {
    (
        unset "${!GIT_@}"
        export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL="$GITHUB_WORK/gitconfig"
        export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/bin/false SSH_ASKPASS=/bin/false
        exec git "$@"
    )
}

github_git_setup() { # git base url
    local entry
    : >"$GITHUB_WORK/gitconfig"
    # An empty helper clears the list; git asks the second one for this host only. The checkout can
    # belong to another user than the job, and git reads it through its .git directory.
    for entry in "credential.helper=" "credential.$1.helper=$GITHUB_CREDENTIAL_HELPER" \
        "http.followRedirects=false" "http.lowSpeedLimit=1000" "http.lowSpeedTime=60" \
        "core.hooksPath=/dev/null" "protocol.allow=never" "protocol.$GITHUB_PROTO.allow=always" "protocol.file.allow=always" \
        "safe.directory=$GITHUB_CHECKOUT" "safe.directory=$GITHUB_CHECKOUT/.git"; do
        github_git config --file "$GITHUB_WORK/gitconfig" --add "${entry%%=*}" "${entry#*=}"
    done
    github_git init --quiet --bare --template= "$GITHUB_WORK/refs.git"
}

# The object GitHub has at a ref, from the output of ls-remote, or nothing.
github_listed_oid() { # ls-remote-output ref
    awk -F'\t' -v ref="$2" '$2 == ref { print $1 }' <<<"$1"
}

# github_push_refs <ref>...: brings main and stable (refs/heads/...) on GitHub to what the checkout
# fetched from GitLab: refs/remotes/origin/<branch>. Every ref is checked before the first push: it
# must be a fast-forward and no pushed commit may hold a workflow file. A failed check pushes
# nothing. A branch on which GitHub is ahead with commits GitLab has (a newer run mirrored first)
# is skipped. The refs are pushed one by one in the given order; name main first,
# because the first branch pushed to an empty repository can become its default branch.
# Safe to rerun: refs that are already there are skipped.
github_push_refs() {
    [[ $# -gt 0 ]] || die "github_push_refs: no ref"
    local ref from oid refs=() refspecs=()
    [[ "$(github_git -C "$GITHUB_CHECKOUT" rev-parse --is-shallow-repository)" == false ]] ||
        die "$GITHUB_CHECKOUT is shallow or not a repository: fetch the full history (GIT_DEPTH: \"0\")"
    for ref in "$@"; do
        [[ "$ref" =~ $GITHUB_REF_PATTERN ]] || die "$ref is never pushed to GitHub: only main and stable are"
        from="refs/remotes/origin/${ref#refs/heads/}"
        github_git -C "$GITHUB_CHECKOUT" rev-parse --quiet --verify "$from" >/dev/null || die "$from is not in $GITHUB_CHECKOUT"
        refs+=("$ref")
        refspecs+=("$from:$ref")
    done
    github_git -C "$GITHUB_WORK/refs.git" fetch --quiet --no-tags "$GITHUB_CHECKOUT" "${refspecs[@]}" ||
        die "could not read the refs of $GITHUB_CHECKOUT"

    local listed="" theirs ahead pending=() oids=() known=()
    if [[ "$GITHUB_DRY_RUN" != 1 ]]; then listed="$(github_list_refs "${refs[@]}")" || exit 1; fi
    for ref in "${refs[@]}"; do
        oid="$(github_git -C "$GITHUB_WORK/refs.git" rev-parse --verify "$ref")"
        theirs="$(github_listed_oid "$listed" "$ref")"
        ahead=0
        if [[ -n "$theirs" && "$theirs" != "$oid" ]]; then
            github_check_update "$ref" "$theirs" "$oid" || ahead=1
        fi
        if [[ -n "$theirs" ]] && github_git -C "$GITHUB_WORK/refs.git" cat-file -e "$theirs" 2>/dev/null; then
            known+=("^$theirs")
        fi
        if [[ "$theirs" == "$oid" ]]; then
            log_skip "$ref is already at ${oid:0:12} on GitHub"
            continue
        fi
        if [[ "$ahead" == 1 ]]; then
            log_skip "$ref is already ahead of ${oid:0:12} on GitHub, at ${theirs:0:12}, which GitLab has"
            continue
        fi
        pending+=("$ref")
        oids+=("$oid")
    done
    [[ ${#pending[@]} -gt 0 ]] || return 0
    local i
    for i in "${!pending[@]}"; do
        github_refuse_workflows "${pending[$i]}" "${oids[$i]}" ${known[@]+"${known[@]}"}
    done
    for i in "${!pending[@]}"; do
        github_push_ref "${pending[$i]}" "${oids[$i]}"
    done
}

github_list_refs() { # ref...
    github_git ls-remote "$GITHUB_GIT_URL" "$@" ||
        die "could not list the refs of $GITHUB_GIT_URL: check that GitHub is reachable and the repository exists"
}

# Returns 0 when GitHub's ref may move from its object to ours without force, and 1 when it is a
# branch that must stay: GitHub is ahead of us on the history GitLab has now. Fails otherwise.
github_check_update() { # ref their-oid our-oid
    if github_is_ancestor "$2" "$3"; then return 0; fi
    # GitLab may have moved since the checkout was fetched, and a newer run mirrored it.
    github_refetch_branch "$1"
    if github_is_ancestor "$2" "refs/gitlab/${1#refs/heads/}" && github_is_ancestor "$3" "$2"; then
        return 1
    fi
    die "$1 has diverged: GitHub is at ${2:0:12}, which is not in the history of ${3:0:12} on GitLab; it is never overwritten (docs/pipeline.md#mirror)"
}

# Fails also when refs.git lacks one of the two objects.
github_is_ancestor() { # ancestor descendant
    github_git -C "$GITHUB_WORK/refs.git" merge-base --is-ancestor "$1" "$2" 2>/dev/null
}

# Fetches a branch from GitLab again, into refs/gitlab/<branch> of the checkout and of refs.git. Only
# the checkout's git settings can log in to GitLab, so this git runs with them and without the GitHub
# token; no tracking branch or tag of the checkout changes.
github_refetch_branch() { # ref
    local fresh="refs/gitlab/${1#refs/heads/}"
    (
        unset WT_GITHUB_MIRROR_TOKEN "${!GIT_TRACE@}" GIT_CURL_VERBOSE
        GIT_TERMINAL_PROMPT=0 exec git -C "$GITHUB_CHECKOUT" -c core.hooksPath=/dev/null \
            fetch --quiet --no-tags --no-recurse-submodules --refmap= origin "+$1:$fresh"
    ) || die "could not fetch $1 from GitLab again to compare it with GitHub: retry the job"
    github_git -C "$GITHUB_WORK/refs.git" fetch --quiet --no-tags "$GITHUB_CHECKOUT" "+$fresh:$fresh" ||
        die "could not read $fresh of $GITHUB_CHECKOUT"
}

# GitHub refuses such a push without the workflow scope, which the token lacks on purpose: a
# workflow would run on GitHub with access to the mirror. A file that was removed again still counts.
github_refuse_workflows() { # ref oid [^known-oid...]
    local ref="$1" oid="$2" hit
    shift 2
    hit="$(github_git -C "$GITHUB_WORK/refs.git" ls-tree "$oid" -- .github/workflows)" || die "could not read the tree of $ref"
    [[ -z "$hit" ]] ||
        die "$ref holds .github/workflows, which is never mirrored: remove it (docs/pipeline.md#mirror)"
    hit="$(github_git -C "$GITHUB_WORK/refs.git" rev-list --full-history --max-count=1 "$oid" "$@" -- .github/workflows)" ||
        die "could not read the history of $ref"
    [[ -z "$hit" ]] ||
        die "commit ${hit:0:12} in the history of $ref changes .github/workflows; GitHub refuses it (docs/pipeline.md#mirror)"
}

github_push_ref() { # ref oid
    local ref="$1" oid="$2" listed
    if [[ "$GITHUB_DRY_RUN" == 1 ]]; then
        printf '[dry-run] git push %s %s:%s\n' "$GITHUB_GIT_URL" "$oid" "$ref" >&2
        return 0
    fi
    if github_git -C "$GITHUB_WORK/refs.git" push --quiet --no-verify "$GITHUB_GIT_URL" "$oid:$ref"; then
        log_ok "pushed $ref at ${oid:0:12}"
        return 0
    fi
    listed="$(github_list_refs "$ref")" || exit 1
    if [[ "$(github_listed_oid "$listed" "$ref")" == "$oid" ]]; then
        log_ok "$ref is at ${oid:0:12} (pushed concurrently)"
        return 0
    fi
    die "GitHub refused $ref at ${oid:0:12}: check that WT_GITHUB_MIRROR_TOKEN is valid and may push, and the rules of the repository (docs/pipeline.md#mirror)"
}
