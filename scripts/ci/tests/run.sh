#!/usr/bin/env bash
# Runs every test of the scripts. No network beyond 127.0.0.1 and no real key.
#
# Usage: scripts/ci/tests/run.sh [name...]
#   name   a test without its suffix, such as mirror-github; default all of them
# Needs the tools of the pipeline image: bash, git, node, curl, minisign 2 and tar, on Linux. Takes about
# six minutes, most of it for signatures with a password.
# Exit: 0 every test passed; 1 one failed.
# shellcheck source=../../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"

cd "$GW_ROOT"
TESTS=("$@")
[[ $# -gt 0 ]] || TESTS=(steam-server-list checks check-spelling check-environment-scope compatibility mirror-github publish-stable)
FAILED=()
for name in "${TESTS[@]}"; do
    log_info "$name"
    if [[ -f "scripts/ci/tests/$name.mjs" ]]; then
        node --test "scripts/ci/tests/$name.mjs" || FAILED+=("$name")
    else
        bash "scripts/ci/tests/$name.sh" || FAILED+=("$name")
    fi
done
[[ ${#FAILED[@]} -eq 0 ]] || die "failed: ${FAILED[*]}"
log_ok "all tests passed: ${TESTS[*]}"
