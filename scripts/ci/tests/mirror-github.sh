#!/usr/bin/env bash
# Tests the GitHub mirror (scripts/ci/mirror-github.sh, scripts/lib/github.sh) against a stub that
# serves git over HTTP from local bare repositories (stub-github.mjs). No network beyond 127.0.0.1, no
# real token; nothing outside a temporary directory is written.
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/tests/github.sh, reduced to the mirror and changed for
# main and stable.
#
# Usage: scripts/ci/tests/mirror-github.sh
# Needs: node, git, curl.
#
# Cases: a dry run; the first push before and after the first publish; a rerun; GitHub behind, ahead
# and diverged; workflow files; a shallow checkout; other refs; a refusing server and wrong tokens;
# hostile git settings; the login for one host only; refused settings. Last, the token is absent from
# the output and the arguments of every command.
# Exit: 0 every check passed; 1 one failed.
# shellcheck source=../../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
# shellcheck source=helpers.sh
source "$GW_ROOT/scripts/ci/tests/helpers.sh"

require_cmd node
require_cmd git
require_cmd curl

readonly MIRROR="$GW_ROOT/scripts/ci/mirror-github.sh"
record git curl

#region stub and fixtures
TOKEN="$(random_value)"
mkdir -p "$T/github/stub"
export STUB_TOKEN="$TOKEN"
stub_start "$GW_ROOT/scripts/ci/tests/stub-github.mjs" "$T/requests.log" "$T/github"
unset STUB_TOKEN
: >"$T/requests.log"
export GW_GITHUB_TEST_URL="$STUB" WT_GITHUB_MIRROR_TOKEN="$TOKEN"

# The GitLab side: main, a feature branch and a tag; stable comes with the first publish.
git init -q -b main "$T/seed"
commit "$T/seed" "feat: a" a.txt
commit "$T/seed" "feat: b" .github/PULL_REQUEST_TEMPLATE.md
git -C "$T/seed" tag v1.0.0
git -C "$T/seed" checkout -q -b feat/secret
commit "$T/seed" "feat: unfinished"
git -C "$T/seed" checkout -q main

# world <name> [unpublished]: an own GitLab repository, its checkout as the runner leaves it and an
# empty GitHub repository.
world() {
    GITLAB="$T/$1/gitlab"
    CHECKOUT="$T/$1/checkout"
    GITHUB="$T/github/stub/$1.git"
    mkdir "$T/$1"
    cp -R "$T/seed" "$GITLAB"
    if [[ $# -eq 1 ]]; then publish; fi
    git init -q --bare "$GITHUB"
    git init -q "$CHECKOUT"
    git -C "$CHECKOUT" remote add origin "file://$GITLAB"
    export GW_REPO="$CHECKOUT" GW_GITHUB_REPOSITORY="stub/$1"
    runner_fetch
}
# Adds a commit to stable, which shares no history with main.
publish() {
    local parent=() old
    if old="$(git -C "$GITLAB" rev-parse --quiet --verify refs/heads/stable)"; then parent=(-p "$old"); fi
    git -C "$GITLAB" update-ref refs/heads/stable \
        "$(git -C "$GITLAB" commit-tree -m "publish: catalog" ${parent[@]+"${parent[@]}"} 'main^{tree}')"
}
runner_fetch() {
    git -C "$CHECKOUT" fetch -q --prune origin '+refs/heads/*:refs/remotes/origin/*' '+refs/tags/*:refs/tags/*'
}
mirror() { under_test bash "$MIRROR" "$@"; }
refs() { git -C "$1" for-each-ref --format='%(refname) %(objectname)' "${@:2}"; }
# GitHub holds exactly the mirrored refs of GitLab, with the same objects.
in_sync() { [[ "$(refs "$GITHUB")" == "$(refs "$GITLAB" refs/heads/main refs/heads/stable)" ]]; }
pushes() { grep -c '^POST .*/git-receive-pack 200$' "$T/requests.log" || true; }
# refused <pattern> [command...]: the mirror fails with the message and leaves GitHub as it was.
refused() {
    local before pattern="$1"
    shift
    [[ $# -gt 0 ]] || set -- mirror
    before="$(refs "$GITHUB")"
    fails_with "$pattern" "$@" && [[ "$(refs "$GITHUB")" == "$before" ]]
}
# Runs library functions as a script would.
# shellcheck disable=SC2016 # expanded by the inner shell
readonly LIB='source "$GW_ROOT/scripts/lib/common.sh"; source "$GW_ROOT/scripts/lib/github.sh"; trap github_cleanup EXIT; github_init; '
lib() { under_test bash -c "$LIB$1" lib "${@:2}"; }
#endregion

#region mirror
world mirror unpublished
check "a dry run succeeds without a token" run env -u WT_GITHUB_MIRROR_TOKEN bash "$MIRROR" --dry-run
check "it prints the push of main" \
    grep -q "^\[dry-run\] git push $STUB/stub/mirror.git $(git -C "$GITLAB" rev-parse main):refs/heads/main$" "$T/out.log"
check "it sends no request" not test -s "$T/requests.log"

check "before the first publish only main is mirrored" run mirror
check "the job says so" grep -q "no branch stable yet" "$T/out.log"
check "GitHub has main and nothing else" in_sync
publish
runner_fetch
check "stable follows once it exists" run mirror
check "GitHub has main and stable and nothing else" in_sync

before="$(pushes)"
check "a rerun succeeds" run mirror
check "it pushes nothing" test "$(pushes)" = "$before"

commit "$GITLAB" "fix: c"
publish
commit "$GITLAB" "fix: d"
publish
runner_fetch
check "a mirror that is behind catches up" run mirror
check "GitHub is in sync again" in_sync

world first
check "the first push of both branches succeeds" run mirror
check "GitHub has both" in_sync
check "main is pushed first" test "$(grep -m 1 'pushed refs/' "$T/out.log" | grep -o 'refs/[^ ]*')" = refs/heads/main
#endregion

#region ahead and diverged
# The branch passes, is reported as ahead and stays as it is on GitHub.
kept() { # branch
    local before
    before="$(refs "$GITHUB" "refs/heads/$1")"
    run mirror && grep -q "refs/heads/$1 is already ahead" "$T/out.log" &&
        [[ "$(refs "$GITHUB" "refs/heads/$1")" == "$before" ]]
}
world ahead
run mirror || fail "the first push of the ahead case"
# A newer run mirrored after this job fetched: GitHub has commits the checkout lacks.
commit "$GITLAB" "fix: newer"
publish
git -C "$GITLAB" push -q "$GITHUB" main stable
# The fetch from GitLab fails here if it can see the GitHub token.
# shellcheck disable=SC2016 # expanded by the shell git starts
git -C "$CHECKOUT" config remote.origin.uploadpack 'test -z "$WT_GITHUB_MIRROR_TOKEN" && git-upload-pack'
check "main on which GitHub is ahead, with commits of GitLab, is left as it is" kept main
check "stable is as well" kept stable
git -C "$CHECKOUT" config remote.origin.url "file://$T/ahead/none"
check "a failed fetch from GitLab is reported as such" refused "could not fetch refs/heads/main from GitLab again"

foreign_commit() { # branch
    git clone -q "$GITHUB" "$T/clone-$1" -b "$1"
    commit "$T/clone-$1" "docs: edited on GitHub"
    git -C "$T/clone-$1" push -q origin "$1"
}
world diverged
run mirror || fail "the first push of the diverged case"
foreign_commit main
check "a foreign commit on top of ours is refused" refused "refs/heads/main has diverged"
commit "$GITLAB" "fix: c"
publish
runner_fetch
check "a diverged main is refused, and stable is not pushed either" refused "refs/heads/main has diverged"

world foreign
run mirror || fail "the first push of the foreign case"
foreign_commit stable
commit "$GITLAB" "fix: c"
publish
runner_fetch
check "a diverged stable is refused, and main is not pushed either" refused "refs/heads/stable has diverged"

world rewritten
run mirror || fail "the first push of the rewritten case"
git -C "$GITLAB" commit -q --amend -m "feat: rewritten"
runner_fetch
check "a branch rewritten on GitLab is refused" refused "refs/heads/main has diverged"
#endregion

#region refused content and settings
world workflow
commit "$GITLAB" "ci: github" .github/workflows/ci.yml
runner_fetch
check "a workflow file is refused before the first push" refused "holds .github/workflows"
check "a dry run refuses it too" refused "holds .github/workflows" mirror --dry-run
git -C "$GITLAB" rm -q .github/workflows/ci.yml
commit "$GITLAB" "ci: drop github"
runner_fetch
check "a workflow file that was removed again is refused" refused "changes .github/workflows"

world shallow
git clone -q --depth 1 --no-single-branch "file://$GITLAB" "$T/shallow/clone"
check "a shallow checkout is refused" refused "is shallow" env GW_REPO="$T/shallow/clone" bash "$MIRROR"

world refs
for ref in refs/heads/feat/secret refs/tags/v1.0.0 refs/heads/main:refs/heads/x +refs/heads/main "--mirror"; do
    # shellcheck disable=SC2016 # expanded by the inner shell
    check "$ref is refused" refused "never pushed to GitHub" lib 'github_push_refs refs/heads/main "$1"' "$ref"
done

world server
stub_config() { curl -sS --fail -X POST --data-binary "$1" "$STUB/__config" >/dev/null; }
stub_config '{"push": false}'
check "a push GitHub refuses fails with a hint" refused "GitHub refused refs/heads/main"
stub_config '{"push": true, "permission": false}'
check "a token without push permission fails with a hint" refused "may not push to stub/server"
stub_config '{"permission": true}'
check "git with a wrong token fails with a hint" refused "GitHub refused refs/heads/main" \
    env WT_GITHUB_MIRROR_TOKEN="x$TOKEN" bash -c "$LIB"'github_push_refs refs/heads/main'
run mirror || fail "the first push of the server case"
check "an expired token fails even when there is nothing to push" fails_with "expired or was revoked" \
    env WT_GITHUB_MIRROR_TOKEN="x$TOKEN" bash "$MIRROR"
check "a missing repository fails with a hint" refused "could not list the refs" \
    env GW_GITHUB_REPOSITORY=stub/none bash -c "$LIB"'github_push_refs refs/heads/main'
check "a missing token fails with a hint" refused "is not set: only jobs of environment github" \
    env -u WT_GITHUB_MIRROR_TOKEN bash "$MIRROR"
check "a token with a line break is refused" refused "unexpected characters" \
    env WT_GITHUB_MIRROR_TOKEN="$TOKEN"$'\nX-Other: 1' bash "$MIRROR"
#endregion

#region isolation
world hostile
git -C "$CHECKOUT" config "url.http://127.0.0.1:1/.insteadOf" "$STUB/"
git -C "$CHECKOUT" config http.proxy "http://127.0.0.1:1"
git -C "$CHECKOUT" config credential.helper '!touch hostile-helper; false'
printf '#!/bin/sh\nexit 1\n' >"$CHECKOUT/.git/hooks/pre-push"
chmod +x "$CHECKOUT/.git/hooks/pre-push"
cp "$CHECKOUT/.git/config" "$T/hostile/gitconfig"
check "the git settings and hooks of the checkout and the user have no effect" \
    run env GIT_CONFIG_GLOBAL="$T/hostile/gitconfig" bash "$MIRROR"
check "GitHub is in sync with them" in_sync
check "the token is not written to the checkout" not grep -rqF -- "$TOKEN" "$CHECKOUT"

credential() { # protocol host
    # shellcheck disable=SC2016 # expanded by the inner shell
    lib 'printf "protocol=%s\nhost=%s\n\n" "$1" "$2" | github_git credential fill' "$1" "$2" 2>/dev/null
}
check "the login is given to the GitHub host" grep -qxF "password=$TOKEN" <<<"$(credential http "${STUB#http://}" || true)"
check "to no other host" not grep -qF "$TOKEN" <<<"$(credential http 127.0.0.1:1 || true)"
check "to no other protocol" not grep -qF "$TOKEN" <<<"$(credential https "${STUB#http://}" || true)"

# shellcheck disable=SC2016 # expanded by the inner shell
real_urls() { env -u GW_GITHUB_TEST_URL GW_DRY_RUN=1 GW_GITHUB_REPOSITORY=owner/name bash -c "$LIB"'printf "%s\n" "$GITHUB_API" "$GITHUB_GIT_URL"'; }
check "without the test address the library talks to GitHub over https" run real_urls
check "the addresses are the ones of the repository" test "$(grep '^http' "$T/out.log" | tr '\n' ' ')" = \
    "https://api.github.com/repos/owner/name https://github.com/owner/name.git "
check "the test address is refused in a job with an environment" refused "it is for the tests only" env CI_ENVIRONMENT_NAME=github bash "$MIRROR"
for url in http://example.test https://127.0.0.1:1 "http://127.0.0.1:1@example.test"; do
    check "the test address $url is refused" refused "must be http://127.0.0.1" env GW_GITHUB_TEST_URL="$url" bash "$MIRROR"
done
for name in "" name owner/.. owner/name.git owner/name/x "owner/na me"; do
    check "the repository '$name' is refused" refused "must be <owner>/<name>" env GW_GITHUB_REPOSITORY="$name" bash "$MIRROR"
done
check "shell tracing is refused" refused "shell tracing" bash -x "$MIRROR"

world traced
check "a push with git tracing in the environment succeeds" \
    run env GIT_TRACE=1 GIT_TRACE_CURL=1 GIT_CURL_VERBOSE=1 GIT_TRACE_REDACT=0 bash "$MIRROR"
check "it traced nothing, so no header with the token is printed" not grep -qi "authorization\|trace:" "$T/out.log"
#endregion

for file in "$T/all.log" "$T/args.log"; do
    check "$(basename "$file") is not empty" test -s "$file"
    check "$(basename "$file") holds no token" not grep -qF -- "$TOKEN" "$file"
done
finish "mirror-github"
