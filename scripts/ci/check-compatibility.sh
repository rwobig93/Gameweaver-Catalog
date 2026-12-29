#!/usr/bin/env bash
# Checks the catalog with a real gw-server: every entry is valid, nothing servers depend on is lost
# since the published catalog, and the committed schemas are the ones the program writes.
#
# Usage: scripts/ci/check-compatibility.sh release|develop
#   release   with the newest Gameweaver release
#   develop   with the newest build of Gameweaver's develop branch
#
# Until a release has the 'gw-server catalog' commands, develop decides; from then on the release
# decides and develop only warns of what is coming.
#
# Steps:
#   1. fetch and verify the program (scripts/lib/gameweaver.sh)
#   2. gw-server catalog validate on the content of HEAD
#   3. gw-server catalog compare with the branch stable; skipped while there is no stable
#   4. gw-server catalog schema, compared with schemas/. Different schemas only warn
#
# Env: GW_GIT_REMOTE   where stable is read from; default the remote origin of the checkout
# Exit: 0 passed; 75 not decisive: no such program yet while the other source decides, a problem
#   that only develop reports, or schemas that differ. The job shows a warning (allow_failure in
#   .gitlab/ci/check.yml); 1 the catalog is refused, or no program could check it at all.
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
# shellcheck source=../lib/gameweaver.sh
source "$GW_ROOT/scripts/lib/gameweaver.sh"

readonly WARN=75

WORK="$(mktemp -d)"
readonly WORK
trap 'rm -rf "${WORK:?}"' EXIT

# Ends with a warning when another source decides, else with a failure.
not_decisive() { # source message
    if [[ "$1" == release ]]; then
        log_warn "$2. compat:develop decides instead"
        exit "$WARN"
    fi
    local rc=0
    mkdir -p "$WORK/release"
    # In a subshell: a failed lookup must not end this script without the message below.
    (gameweaver_find_release "$WORK/release") >/dev/null 2>&1 || rc=$?
    if [[ "$rc" -eq 0 ]]; then
        log_warn "$2. Not blocking: compat:release decides"
        exit "$WARN"
    fi
    die "$2. No Gameweaver release can check the catalog either, so nothing has checked it"
}

# The published catalog in $WORK/stable; returns 1 when nothing was published yet.
published_tree() {
    local remote="${GW_GIT_REMOTE:-origin}" listed
    listed="$(git -C "$GW_ROOT" ls-remote "$remote" refs/heads/stable)" || die "could not ask GitLab for the branch stable"
    [[ -n "$listed" ]] || return 1
    git -C "$GW_ROOT" fetch --quiet --no-tags --depth 1 "$remote" "+refs/heads/stable:refs/check/stable" ||
        die "could not fetch the branch stable"
    export_tree refs/check/stable "$WORK/stable"
}

main() {
    local source="${1:-}" program rc=0 warned=0
    [[ $# -eq 1 && "$source" =~ ^(release|develop)$ ]] || die "usage: scripts/ci/check-compatibility.sh release|develop"
    program="$WORK/program/gw-server"
    gameweaver_fetch "$source" "$WORK/program" || rc=$?
    if [[ "$rc" -eq "$GW_NO_PROGRAM" ]]; then not_decisive "$source" "The catalog was NOT checked with Gameweaver ($source)"; fi
    [[ "$rc" -eq 0 ]] || exit "$rc"

    export_tree HEAD "$WORK/tree"
    log_info "validate"
    if ! gameweaver_run "$program" catalog validate "$WORK/tree"; then
        if [[ "$source" == develop ]]; then not_decisive develop "Gameweaver $FOUND_VERSION refuses the catalog"; fi
        die "Gameweaver $FOUND_VERSION refuses the catalog"
    fi

    if published_tree; then
        log_info "compare with the published catalog"
        if ! gameweaver_run "$program" catalog compare "$WORK/stable" "$WORK/tree"; then
            if [[ "$source" == develop ]]; then not_decisive develop "Gameweaver $FOUND_VERSION refuses the step from the published catalog"; fi
            die "this change would break servers that use the published catalog (docs/entries.md#changing-an-entry)"
        fi
    else
        log_skip "nothing is published yet, so there is nothing to compare with"
    fi

    cp -R "$WORK/tree" "$WORK/schemas"
    gameweaver_run "$program" catalog schema "$WORK/schemas" >/dev/null
    if ! diff -r "$WORK/tree/schemas" "$WORK/schemas/schemas" >/dev/null; then
        log_warn "schemas/ differs from what Gameweaver $FOUND_VERSION writes; update it with 'gw-server catalog schema'"
        warned=1
    fi
    [[ "$warned" == 0 ]] || exit "$WARN"
    log_ok "Gameweaver $FOUND_VERSION ($source) accepts the catalog"
}

main "$@"
