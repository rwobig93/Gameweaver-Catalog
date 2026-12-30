#!/usr/bin/env bash
# Tests of scripts/ci/check-spelling.sh against a throwaway git repository. No network.
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/tests/check-spelling.sh, with the exceptions of this
# repository.
#
# Usage: scripts/ci/tests/check-spelling.sh
# Exit: 0 every check passed; 1 one failed.
# shellcheck source=../../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
# shellcheck source=helpers.sh
source "$GW_ROOT/scripts/ci/tests/helpers.sh"

readonly WORK="$T/work"
git init -q "$WORK"
printf 'ignored.txt\n' >"$WORK/.gitignore"

# put <file> <text>: a new file, untracked as it is before its first commit.
put() {
    mkdir -p "$WORK/$(dirname "$1")"
    printf '%s\n' "$2" >"$WORK/$1"
}
spelling() { run bash "$GW_ROOT/scripts/ci/check-spelling.sh" "$WORK"; }
reported() { check "reports $1" grep -qF -- "$1" "$T/out.log"; }

# Nothing here may be reported: US words, words that only look British, a word that appears only
# across a camelCase border, the exceptions, and an ignored file.
put docs/us.md "The catalog of favorite servers was canceled; the license is gray."
put docs/same.md "Exercise, advise, promise, surprise, precise, otherwise, enterprise, organism"
put docs/near.md "analyses, enrolled, enrolls, fulfilled, programmed, programmer, four hours, optimistic"
put scripts/camel.mjs "percentRemaining + splitResult + inspectResult"
put games/x/game.json '    "name": "Colour Defence",'
put steam/servers.json '    { "app_id": 1, "name": "Armour Harbour" }'
put keys/x.pub "RWcolour"
put README.md "| Colour Defence | [games/x](games/x/README.md) | No | Linux |"
put ignored.txt "the colour"
check "accepts US English and the exceptions" spelling

put docs/british.md "first line
The catalogue of games."
put scripts/names.mjs "function normaliseEmail() {}
let is_hex_colour = 1;
const NOT_CANCELLABLE = 1;
class SteamCatalogue {}"
put docs/several.md "the licence, serialisation and enrolment"
put docs/colours.md "a"
# The exceptions hold only for their path and their text
put games/x/game.json '    "description": "Pick a colour",'
put games/x/README.md "Colour Defence"
put README.md "Pick a colour
| Colour Defence | [games/x](games/x/README.md) | No | Linux |"
check "refuses British spellings" not spelling
reported 'docs/british.md:2: "catalogue" is British, use the US form (catalog)'
reported 'scripts/names.mjs:1: "normalise"'
reported 'scripts/names.mjs:2: "colour"'
reported 'scripts/names.mjs:3: "cancellable"'
reported 'scripts/names.mjs:4: "catalogue"'
reported 'docs/several.md:1: "licence"'
reported 'docs/several.md:1: "serialisation"'
reported 'docs/several.md:1: "enrolm"'
reported 'docs/colours.md (file name): "colour"'
reported 'games/x/game.json:1: "colour"'
reported 'games/x/README.md:1: "colour"'
reported 'README.md:1: "colour"'
check "reports nothing twice and nothing else" test "$(grep 'is British' "$T/out.log" | sort -u | wc -l)" = 13

finish "check-spelling"
