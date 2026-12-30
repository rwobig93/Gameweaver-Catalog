#!/usr/bin/env bash
# Keeps the repository in US English: fails on a British spelling in a file or a file name.
# Identifiers count too: camelCase, snake_case and kebab-case names are split into words.
#
# Usage: check-spelling.sh [directory]   (default: this repository; any git working tree)
#
# Checks tracked and untracked files that git does not ignore. Prints every hit with the US form.
# From Gameweaver v0.2.0 (9440d00), scripts/ci/check-spelling.sh, with the exceptions of this repository.
# Exit: 0 nothing found; 1 a British spelling or a missing tool.
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

require_cmd git
require_cmd awk
cd "${1:-$GW_ROOT}"

# One "<pattern> <US form>" per line. The pattern is an extended regular expression in lower case;
# it matches anywhere in a word, so `favour` also covers favourites. Words that are valid in US
# English (advise, compromise, exercise, promise, surprise, analyses, dialog boxes) must not match.
WORDS="$(
    cat <<'LIST'
(authori|canonicali|capitali|categori|centrali|characteri|containeri|customi|digiti|emphasi)s(e|ing|ation|able) -ize
(equali|finali|formali|generali|harmoni|initiali|itemi|locali|materiali|maximi|memori|minimi)s(e|ing|ation|able) -ize
(moderni|neutrali|normali|optimi|organi|parameteri|penali|personali|prioriti|randomi|reali)s(e|ing|ation|able) -ize
(recogni|saniti|seriali|speciali|stabili|standardi|summari|synchroni|tokeni|utili|vectori)s(e|ing|ation|able) -ize
(virtuali|visuali|zeroi|apologi|critici|scrutini|anonymi|polari)s(e|ing|ation|able) -ize
analys(ed|ing|er)|analyse([^s]|$) analyze
(paraly|cataly)s(ed|ing)|(paraly|cataly)se([^s]|$) -yze
armour armor
behaviour behavior
colour color
endeavour endeavor
favour favor
flavour flavor
harbour harbor
honour honor
humour humor
labour labor
neighbour neighbor
odour odor
rumour rumor
savour savor
vapour vapor
vigour vigor
centre|centring center
fibre fiber
litre|millimetre|centimetre|kilometre -er
manoeuvre maneuver
meagre meager
theatre theater
catalogue catalog
analogue analog
dialogue dialog
cancell(ed|ing|able|er) canceled, canceling, cancelable
channell(ed|ing) channeled, channeling
diall(ed|ing|er) dialed, dialing
fuell(ed|ing) fueled, fueling
labell(ed|ing) labeled, labeling
levell(ed|ing) leveled, leveling
marshall(ed|ing) marshaled, marshaling
modell(ed|ing) modeled, modeling
signall(ed|ing) signaled, signaling
totall(ed|ing) totaled, totaling
travell(ed|ing|er) traveled, traveling
tunnell(ed|ing) tunneled, tunneling
benefitt(ed|ing) benefited, benefiting
focuss(ed|ing) focused, focusing
targett(ed|ing) targeted, targeting
enrol([^l]|$) enroll
fulfil([^l]|$) fulfill
instalment installment
skilful skillful
wilful willful
defence defense
offence offense
pretence pretense
licence|licencing license
practise practice
acknowledgement acknowledgment
judgement judgment
artefact artifact
dependant dependent
aluminium aluminum
cheque check
grey gray
programme([^dr]|$) program
sceptic skeptic
learnt learned
whilst while
amongst among
afterwards afterward
(back|down|in|on|out|up|to)wards -ward
LIST
)"

# Exceptions, one "<path pattern> <text pattern>" per line; the text is taken out before the
# check. Both are extended regular expressions and case-sensitive.
ALLOW="$(
    grep -v '^#' <<'LIST'
# Names of games and studios as their owners write them
^steam/(servers|overrides)\.json$ .*
^games/[^/]+/game\.json$ "(name|slug)": ".*"
^README\.md$ ^\| .* \| \[games/
# License texts
^LICENSE$ .*
# Keys: base64 can spell anything
\.pub$ .*
# This word list and its test
^scripts/ci/(tests/)?check-spelling\.sh$ .*
LIST
)"

prefilter="$(sed 's/ .*//' <<<"$WORDS" | paste -sd '|' -)"

# Every candidate line as "path:line:text", then the file names in the same form with line 0.
candidates() {
    LC_ALL=C git grep --untracked -nIiE -e "$prefilter" -- . || [[ $? -eq 1 ]]
    git -c core.quotePath=false ls-files --cached --others --exclude-standard | sort -u | sed 's/.*/&:0:&/'
}

if ! candidates | GW_WORDS="$WORDS" GW_ALLOW="$ALLOW" LC_ALL=C awk '
    BEGIN {
        count = split(ENVIRON["GW_WORDS"], lines, "\n")
        for (i = 1; i <= count; i++) {
            at = index(lines[i], " ")
            word[i] = substr(lines[i], 1, at - 1)
            us[i] = substr(lines[i], at + 1)
        }
        allowed = split(ENVIRON["GW_ALLOW"], lines, "\n")
        for (i = 1; i <= allowed; i++) {
            at = index(lines[i], " ")
            path_re[i] = substr(lines[i], 1, at - 1)
            text_re[i] = substr(lines[i], at + 1)
        }
    }
    {
        at = index($0, ":")
        path = substr($0, 1, at - 1)
        text = substr($0, at + 1)
        at = index(text, ":")
        line = substr(text, 1, at - 1)
        text = substr(text, at + 1)
        for (i = 1; i <= allowed; i++)
            if (path ~ path_re[i]) gsub(text_re[i], " ", text)
        # percentRemaining holds no "centre": a capital after a small letter starts a word
        split_text = ""
        while (match(text, /[a-z0-9][A-Z]/)) {
            split_text = split_text substr(text, 1, RSTART) " "
            text = substr(text, RSTART + 1)
        }
        text = tolower(split_text text)
        for (i = 1; i <= count; i++) {
            rest = text
            while (match(rest, word[i])) {
                found = substr(rest, RSTART, RLENGTH)
                where = line == 0 ? path " (file name)" : path ":" line
                printf "%s: \"%s\" is British, use the US form (%s)\n", where, found, us[i]
                failed = 1
                rest = substr(rest, RSTART + RLENGTH)
            }
        }
    }
    END { exit failed }
' >&2; then
    die "British spellings found; use US English, or add an exception with its reason to ALLOW in scripts/ci/check-spelling.sh"
fi
log_ok "US English everywhere"
