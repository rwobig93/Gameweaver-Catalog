#!/usr/bin/env bash
# Mirrors main and stable from GitLab to GitHub. Run by mirror:github after publish:stable. Other
# branches and tags are never pushed.
#
# Usage: scripts/ci/mirror-github.sh [--dry-run]
#   --dry-run  print the pushes instead of running them (same as GW_DRY_RUN=1); nothing is sent and
#              no token is needed
#
# The refs are the ones the checkout fetched from GitLab (refs/remotes/origin/*), so the job needs a
# clone with the full history. stable is left out until the first publish has made it. Fast-forward
# only: a branch that diverged or a workflow file fails the run before anything is pushed
# (scripts/lib/github.sh, docs/pipeline.md#mirror). A branch on which GitHub is already ahead with
# commits GitLab has is skipped. Safe to rerun.
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/mirror-github.sh, changed for main and stable.
#
# Env: WT_GITHUB_MIRROR_TOKEN, GW_GITHUB_REPOSITORY, GW_REPO, GW_DRY_RUN (scripts/lib/github.sh)
# Exit: 0 GitHub has the branches, or a dry run; 1 a failed check or a refused push.
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
# shellcheck source=../lib/github.sh
source "$GW_ROOT/scripts/lib/github.sh"

main() {
    local dry="${GW_DRY_RUN:-0}"
    case "${1:-}" in
        --dry-run) dry=1 ;;
        "") ;;
        *) die "usage: scripts/ci/mirror-github.sh [--dry-run]" ;;
    esac
    cd "$GW_ROOT" || exit 1
    trap github_cleanup EXIT
    github_init "$dry"
    github_check_access

    # main first: the first branch pushed to an empty repository can become its default branch.
    local refs=(refs/heads/main)
    if github_git -C "$GITHUB_CHECKOUT" rev-parse --quiet --verify refs/remotes/origin/stable >/dev/null; then
        refs+=(refs/heads/stable)
    else
        log_warn "GitLab has no branch stable yet: only main is mirrored"
    fi
    github_push_refs "${refs[@]}"
    log_ok "$GW_GITHUB_REPOSITORY: ${refs[*]#refs/heads/} checked"
}

main "$@"
