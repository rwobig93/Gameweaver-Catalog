#!/usr/bin/env bash
# Lints commit subjects against the Conventional Commits format from CONTRIBUTING.md.
#
# Usage:
#   lint-commits.sh <base> <head> [title]   lint every commit in base..head and an optional MR title
#   lint-commits.sh --file <message-file>   lint the first non-comment line of one message
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/lint-commits.sh.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

readonly PATTERN='^(feat|fix|perf|refactor|docs|test|build|ci|chore|revert)(\([a-z0-9-]+\))?!?: .{1,72}$'

failures=0

# Logs the subject and counts a failure when it does not match the pattern.
check_subject() {
    local subject="${1%$'\r'}"
    if [[ ! "$subject" =~ $PATTERN ]]; then
        log_error "invalid subject: $subject"
        failures=$((failures + 1))
    fi
}

usage() {
    echo "usage: lint-commits.sh <base> <head> [title] | --file <message-file>" >&2
    exit 2
}

if [[ "${1:-}" == "--file" ]]; then
    [[ $# -eq 2 ]] || usage
    subject=""
    while IFS= read -r line || [[ -n "$line" ]]; do
        if [[ "$line" != \#* ]]; then
            subject="$line"
            break
        fi
    done <"$2"
    check_subject "$subject"
else
    [[ $# -ge 2 && $# -le 3 ]] || usage
    cd "$GW_ROOT"
    while IFS= read -r subject; do
        check_subject "$subject"
    done < <(git log --format=%s "$1..$2")
    if [[ -n "${3:-}" ]]; then
        check_subject "$3"
    fi
fi

if ((failures > 0)); then
    die "$failures subject(s) do not match: $PATTERN"
fi
log_ok "commit subjects are valid"
