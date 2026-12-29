#!/usr/bin/env bash
# Publishes the catalog: signs the index and adds one commit to the branch stable, which servers read.
# Run by publish:stable (environment production) on pushes to main and on the weekly schedule.
#
# Usage: scripts/ci/publish-stable.sh <index file>
#   <index file>  the unsigned index.json that publish:index made for this commit (make-index.sh)
#
# The new commit has the last stable as its parent and holds the files of the pipeline's commit plus
# index.json and index.json.minisig2. Never a force push. Before the push, in this order:
#   1. the commit is still the head of main. If not, nothing is published and the job passes: the
#      pipeline of the newer commit publishes
#   2. the index lists exactly the files of the commit, byte for byte
#   3. the sequence becomes the one of the published index plus 1
#   4. the signature verifies with keys/catalog-signing.pub of the same commit
#   5. index and signature are checked again on `git archive` of the new commit, which is what servers
#      download
#   6. main and stable have not moved in the meantime
# Safe to rerun: when stable already holds this index, nothing is pushed. A push whose answer was lost
# counts as done when stable is at the new commit.
#
# Secrets: the key file is rebuilt in a private temporary directory (0700, file 0600) that a trap
# deletes on every exit, the password goes to minisign on stdin, and neither is exported to the
# programs this script starts. The push logs in as gitlab-ci-token with CI_JOB_TOKEN, which acts as
# the user who started the pipeline, through a credential helper that reads the environment. No
# secret is in an argument, a URL or the log. git runs with settings of its own only.
#
# Env:
#   GW_CATALOG_MINISIGN_SECRET_KEY   the second line of the encrypted minisign secret key file
#   GW_CATALOG_MINISIGN_PASSWORD     its password
#   CI_COMMIT_SHA                    the commit to publish
#   CI_SERVER_URL, CI_PROJECT_PATH   the remote (https://<server>/<path>.git)
#   CI_JOB_TOKEN                     push credential; needs the project setting that lets job tokens
#                                    push and a user who may push to the protected branch stable
#   CI_PIPELINE_ID                   optional, named in the commit message
#   GW_GIT_REMOTE                    tests only: a file:// remote; refused in a job with an environment
# Exit: 0 published, already published, or not the head of main any more; 1 anything else, with
#   stable unchanged.
set +x
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# Kept in this shell only; the programs it starts do not get them.
SECRET_KEY="${GW_CATALOG_MINISIGN_SECRET_KEY:-}"
PASSWORD="${GW_CATALOG_MINISIGN_PASSWORD:-}"
export -n SECRET_KEY PASSWORD
unset GW_CATALOG_MINISIGN_SECRET_KEY GW_CATALOG_MINISIGN_PASSWORD

readonly SECRET_KEY_COMMENT="untrusted comment: minisign2 encrypted secret key"
readonly INDEX="index.json"
readonly SIGNATURE="index.json.minisig2"
readonly MAIN=refs/heads/main
readonly STABLE=refs/heads/stable
# shellcheck disable=SC2016 # expanded by the shell git starts for the helper, not here
readonly CREDENTIAL_HELPER='!f() { test "$1" = get || exit 0; printf "username=gitlab-ci-token\npassword=%s\n" "$CI_JOB_TOKEN"; }; f'

WORK="$(mktemp -d)"
readonly WORK
chmod 0700 "$WORK"
trap 'rm -rf "${WORK:?}"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

REPO="$WORK/catalog.git"

remote_url() {
    local url
    if [[ -n "${GW_GIT_REMOTE:-}" ]]; then
        [[ "$GW_GIT_REMOTE" =~ ^file:///[A-Za-z0-9._~/:-]+$ ]] || die "GW_GIT_REMOTE must be a file:// address; it is for the tests only"
        [[ -z "${CI_ENVIRONMENT_NAME:-}" ]] || die "GW_GIT_REMOTE is set in a job of environment $CI_ENVIRONMENT_NAME; it is for the tests only"
        printf '%s' "$GW_GIT_REMOTE"
        return 0
    fi
    [[ -n "${CI_SERVER_URL:-}" && -n "${CI_PROJECT_PATH:-}" && -n "${CI_JOB_TOKEN:-}" ]] ||
        die "set CI_SERVER_URL, CI_PROJECT_PATH and CI_JOB_TOKEN"
    url="${CI_SERVER_URL%/}/$CI_PROJECT_PATH.git"
    [[ "$url" =~ ^https://[a-z0-9.-]+(:[0-9]{1,5})?(/[A-Za-z0-9._~-]+)+\.git$ ]] ||
        die "the remote must be an https URL without credentials, query or fragment"
    printf '%s' "$url"
}

# git in the private repository, without the settings, hooks and tracing of the job or a user.
catalog_git() {
    (
        unset "${!GIT_@}"
        export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL="$WORK/gitconfig" GIT_INDEX_FILE="$WORK/git-index"
        export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/bin/false SSH_ASKPASS=/bin/false
        export GIT_AUTHOR_NAME="Gameweaver catalog" GIT_AUTHOR_EMAIL="catalog@invalid"
        export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
        exec git -C "$REPO" "$@"
    )
}

setup_git() {
    mkdir "$REPO"
    : >"$WORK/gitconfig"
    catalog_git init --quiet --bare --template= .
    catalog_git config --file "$WORK/gitconfig" --add credential.helper ""
    # For this server only.
    if [[ "$URL" == https://* ]]; then
        catalog_git config --file "$WORK/gitconfig" --add "credential.${CI_SERVER_URL%/}.helper" "$CREDENTIAL_HELPER"
    fi
    catalog_git config --file "$WORK/gitconfig" http.followRedirects false
    catalog_git config --file "$WORK/gitconfig" core.hooksPath /dev/null
    catalog_git config --file "$WORK/gitconfig" core.autocrlf false
}

# Sets MAIN_OID and STABLE_OID to what the remote has now; STABLE_OID is empty before the first publish.
read_remote() {
    local listed
    listed="$(catalog_git ls-remote "$URL" "$MAIN" "$STABLE")" || die "could not list the branches of $URL"
    MAIN_OID="$(awk -v r="$MAIN" '$2 == r { print $1 }' <<<"$listed")"
    STABLE_OID="$(awk -v r="$STABLE" '$2 == r { print $1 }' <<<"$listed")"
    [[ -n "$MAIN_OID" ]] || die "$URL has no branch main"
}

# Whether the commit is still the head of main; says so when it is not.
is_head() {
    [[ "$MAIN_OID" != "$SHA" ]] || return 0
    log_skip "main is at ${MAIN_OID:0:12} by now, so ${SHA:0:12} is not published; the pipeline of the newer commit does it"
    return 1
}

# Unpacks a commit as servers get it.
unpack() { # commit dir
    mkdir "$2"
    catalog_git archive --format=tar "$1" | tar -xf - -C "$2"
}

sign_index() { # file public-key sequence
    local key_dir="$WORK/key" errors
    [[ -f "$2" ]] || die "the commit has no keys/catalog-signing.pub"
    mkdir -m 0700 "$key_dir"
    (umask 0077 && printf '%s\n%s\n' "$SECRET_KEY_COMMENT" "$SECRET_KEY" >"$key_dir/catalog.key")
    # stderr only: it holds the reason after the prompt, never the password.
    errors="$(printf '%s' "$PASSWORD" | minisign -S -s "$key_dir/catalog.key" -m "$1" -x "$1.minisig2" \
        -t "Gameweaver catalog, sequence $3, commit $SHA" 2>&1 >/dev/null)" ||
        die "minisign could not sign the index (wrong key or password?): $(sed -e 's/^Password[^:]*: *//' -e '/^$/d' <<<"$errors" | tail -n 1)"
    rm -rf "${key_dir:?}"
    SECRET_KEY="" PASSWORD=""
    minisign -V -q -m "$1" -x "$1.minisig2" -p "$2" >/dev/null ||
        die "the signature does not verify with keys/catalog-signing.pub: the key in CI is not the current one"
}

# Prints the commit that has the files of $SHA plus the index and its signature.
make_commit() { # sequence
    local tree blob file parent=()
    catalog_git read-tree "$SHA"
    for file in "$INDEX" "$SIGNATURE"; do
        blob="$(catalog_git hash-object -w --no-filters "$WORK/$file")"
        catalog_git update-index --add --cacheinfo "100644,$blob,$file"
    done
    tree="$(catalog_git write-tree)"
    if [[ -n "$STABLE_OID" ]]; then parent=(-p "$STABLE_OID"); fi
    printf 'publish: catalog %s\n\nSource: %s\nPipeline: %s\n' "$1" "$SHA" "${CI_PIPELINE_ID:-none}" |
        catalog_git commit-tree "$tree" ${parent[@]+"${parent[@]}"}
}

main() {
    [[ $# -eq 1 ]] || die "usage: scripts/ci/publish-stable.sh <index file>"
    local input="$1" public_key sequence result commit before
    require_cmd git
    require_cmd node
    require_cmd minisign
    [[ -f "$input" && ! -L "$input" ]] || die "not a regular file: $input"
    SHA="${CI_COMMIT_SHA:-}"
    [[ "$SHA" =~ ^[0-9a-f]{40}$ ]] || die "CI_COMMIT_SHA must be a full commit hash"
    URL="$(remote_url)"
    setup_git

    read_remote
    is_head || return 0
    catalog_git fetch --quiet --no-tags "$URL" "+$MAIN:$MAIN" || die "could not fetch main"
    if [[ -n "$STABLE_OID" ]]; then
        catalog_git fetch --quiet --no-tags "$URL" "+$STABLE:$STABLE" || die "could not fetch stable"
        catalog_git show "$STABLE_OID:$INDEX" >"$WORK/published.json" || die "stable has no $INDEX; repair the branch by hand (docs/pipeline.md#repair-stable)"
    fi
    unpack "$SHA" "$WORK/tree"
    [[ ! -e "$WORK/tree/$INDEX" && ! -e "$WORK/tree/$SIGNATURE" ]] || die "$INDEX and $SIGNATURE belong on stable only; remove them from main"

    result="$(node "$GW_ROOT/scripts/ci/stamp-index.mjs" stamp "$input" "$WORK/tree" "$SHA" \
        "$([[ -n "$STABLE_OID" ]] && printf '%s' "$WORK/published.json" || printf -- '-')" "$WORK/$INDEX")" ||
        die "the index was refused; nothing is signed or published"
    if [[ "$result" == published\ * ]]; then
        log_skip "stable already holds this index as sequence ${result#published }"
        return 0
    fi
    sequence="$result"
    [[ "$sequence" =~ ^[1-9][0-9]*$ ]] || die "unexpected answer of stamp-index.mjs"

    [[ -n "$SECRET_KEY" && -n "$PASSWORD" ]] ||
        die "GW_CATALOG_MINISIGN_SECRET_KEY or GW_CATALOG_MINISIGN_PASSWORD is not set: nothing is published, stable stays as it is, and the unsigned index is the artifact of publish:index (docs/pipeline.md#credentials)"
    [[ "$SECRET_KEY" =~ ^[A-Za-z0-9+/=]+$ ]] || die "GW_CATALOG_MINISIGN_SECRET_KEY is not a single base64 line"
    public_key="$WORK/tree/keys/catalog-signing.pub"
    sign_index "$WORK/$INDEX" "$public_key" "$sequence"
    log_info "signed $INDEX: sequence $sequence, sha256 $(sha256sum "$WORK/$INDEX" | cut -d' ' -f1), $(sed -n 's/^untrusted comment: //p' "$public_key" | head -n 1)"

    commit="$(make_commit "$sequence")"
    [[ "$commit" =~ ^[0-9a-f]{40}$ ]] || die "could not make the commit"
    unpack "$commit" "$WORK/download"
    node "$GW_ROOT/scripts/ci/stamp-index.mjs" verify "$WORK/download/$INDEX" "$WORK/download" "$SHA" >/dev/null ||
        die "the commit would not pass the check servers make; nothing is published"
    minisign -V -q -m "$WORK/download/$INDEX" -x "$WORK/download/$SIGNATURE" -p "$public_key" >/dev/null ||
        die "the signature in the commit does not verify; nothing is published"

    before="$STABLE_OID"
    read_remote
    is_head || return 0
    [[ "$STABLE_OID" == "$before" ]] || die "stable moved to ${STABLE_OID:0:12} while this job ran; retry the job"
    if catalog_git push --quiet --no-verify "$URL" "$commit:$STABLE"; then
        log_ok "published sequence $sequence from ${SHA:0:12} as ${commit:0:12} on stable"
        return 0
    fi
    read_remote
    if [[ "$STABLE_OID" == "$commit" ]]; then
        log_ok "published sequence $sequence from ${SHA:0:12} as ${commit:0:12} on stable (the answer to the push was lost)"
        return 0
    fi
    die "the push to stable was refused and stable stays as it is: job tokens must be allowed to push, and the user who started the pipeline, or who owns the schedule, must be a Maintainer (docs/pipeline.md#credentials)"
}

main "$@"
