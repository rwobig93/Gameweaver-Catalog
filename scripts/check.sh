#!/usr/bin/env bash
# Runs the checks of the pipeline that need no download. Run it before you open a merge request.
#
# Usage: scripts/check.sh [<gw-server>]
#   <gw-server>  a Gameweaver server program with the `catalog` commands; also checks what the entries
#                mean, on the files git would commit
# Needs Bash, Git and Node 24 or newer.
# Exit: 0 every check passed; 1 one failed.
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

WORK="$(mktemp -d)"
readonly WORK
trap 'rm -rf "${WORK:?}"' EXIT

main() {
    [[ $# -le 1 ]] || die "usage: scripts/check.sh [<gw-server>]"
    local program="${1:-}" failed=0 file
    require_cmd git
    require_cmd node
    if [[ -n "$program" ]]; then
        [[ -x "$program" ]] || die "$program is not a program"
        program="$(cd "$(dirname "$program")" && pwd)/$(basename "$program")"
    fi
    cd "$GW_ROOT"
    node scripts/ci/check-structure.mjs || failed=1
    node scripts/ci/lint-json.mjs || failed=1
    node scripts/ci/lint-text.mjs || failed=1
    node scripts/update-games-table.mjs --check || failed=1
    bash scripts/ci/check-spelling.sh || failed=1
    bash scripts/ci/check-environment-scope.sh || failed=1
    bash scripts/ci/pin-images.sh check || failed=1
    if [[ -n "$program" ]]; then
        # gw-server refuses every file outside the layout, such as temp/, so it gets a copy.
        while IFS= read -r -d '' file; do
            [[ -f "$file" ]] || continue
            mkdir -p "$WORK/$(dirname "$file")"
            cp "$file" "$WORK/$file"
        done < <(git ls-files -z --cached --others --exclude-standard)
        "$program" catalog validate "$WORK" || failed=1
    else
        log_skip "the entries are not checked by Gameweaver: pass the path of a gw-server program"
    fi
    [[ "$failed" == 0 ]] || die "a check failed"
    log_ok "all checks passed"
}

main "$@"
