#!/usr/bin/env bash
# Writes the unsigned index of the pipeline's commit with gw-server. Run by publish:index, which holds
# no secret: the program is only trusted with making the index, and publish-stable.sh checks the
# result file by file before it signs it.
#
# Usage: scripts/ci/make-index.sh <output file>
#
# The program is the newest Gameweaver release, or the newest develop build while no release has the
# commands. The sequence in the file is a placeholder: publish-stable.sh sets the real one, because
# only the job that pushes knows what was published last.
#
# Env: CI_COMMIT_SHA
# Exit: 0 written; 1 the catalog is refused or no program can make the index.
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
# shellcheck source=../lib/gameweaver.sh
source "$GW_ROOT/scripts/lib/gameweaver.sh"

WORK="$(mktemp -d)"
readonly WORK
trap 'rm -rf "${WORK:?}"' EXIT

main() {
    [[ $# -eq 1 ]] || die "usage: scripts/ci/make-index.sh <output file>"
    local out="$1" sha="${CI_COMMIT_SHA:-}" source rc
    [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || die "CI_COMMIT_SHA must be a full commit hash"
    for source in release develop; do
        rc=0
        gameweaver_fetch "$source" "$WORK/$source" || rc=$?
        [[ "$rc" -eq 0 || "$rc" -eq "$GW_NO_PROGRAM" ]] || exit "$rc"
        [[ "$rc" -ne 0 ]] || break
    done
    [[ "$rc" -eq 0 ]] || die "no Gameweaver build can write the index yet, so nothing is published"

    export_tree "$sha" "$WORK/tree"
    gameweaver_run "$WORK/$source/gw-server" catalog index "$WORK/tree" \
        --sequence 1 --created-at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --commit "$sha"
    mkdir -p "$(dirname "$out")"
    cp "$WORK/tree/index.json" "$out"
    log_ok "wrote $out with Gameweaver $FOUND_VERSION (sha256 $(sha256sum "$out" | cut -d' ' -f1))"
}

main "$@"
