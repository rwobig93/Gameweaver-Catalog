#!/usr/bin/env bash
# Shared parts of the script tests: checks with a count, a private temporary directory, clean git
# settings and wrappers that record what a script hands to other programs. Source this file after
# common.sh; do not execute it.
#
# T is the temporary directory, deleted on exit. stub_start adds a server that is stopped on exit.

[[ -z "${GW_TEST_HELPERS_LOADED:-}" ]] || return 0
GW_TEST_HELPERS_LOADED=1

T="$(mktemp -d)"
readonly T
STUB_PIDS=()
test_cleanup() {
    local pid
    for pid in ${STUB_PIDS[@]+"${STUB_PIDS[@]}"}; do kill "$pid" 2>/dev/null || true; done
    rm -rf "${T:?}"
}
trap test_cleanup EXIT

PASSED=0
FAILED=0
fail() {
    FAILED=$((FAILED + 1))
    log_error "$1"
    if [[ -s "$T/out.log" ]]; then sed 's/^/    | /' "$T/out.log" | tail -n 15 >&2; fi
}
check() { # description command...
    local what="$1"
    shift
    if "$@"; then
        PASSED=$((PASSED + 1))
        log_ok "$what"
    else
        fail "$what"
    fi
}
not() { ! "$@"; }

# Runs a command and keeps its output in out.log, and all output together in all.log.
run() { # command...
    local rc=0
    "$@" >"$T/out.log" 2>&1 || rc=$?
    cat "$T/out.log" >>"$T/all.log"
    return "$rc"
}
exits_with() { # status pattern command...; an empty pattern accepts any output
    local want="$1" pattern="$2" rc=0
    shift 2
    run "$@" || rc=$?
    [[ "$rc" -eq "$want" ]] && { [[ -z "$pattern" ]] || grep -q -- "$pattern" "$T/out.log"; }
}
fails_with() { exits_with 1 "$@"; }

finish() { # name
    [[ "$FAILED" -eq 0 ]] || die "$1: $FAILED of $((PASSED + FAILED)) checks failed"
    log_ok "$1: $PASSED checks passed"
}

# The caller's git settings and the variables of a CI job stay out of the fixtures.
unset "${!GIT_@}" "${!CI_@}" "${!GW_CATALOG_@}" "${!GW_GITHUB_@}" WT_GITHUB_MIRROR_TOKEN GW_DRY_RUN GW_REPO GW_GIT_REMOTE GW_GAMEWEAVER_PACKAGES
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@invalid

# A secret-like value made at runtime; never a credential.
random_value() { printf 'stub-%s-%s-%s-%s' "$RANDOM" "$RANDOM" "$$" "$RANDOM"; }

# record <tool>...: under_test runs a command with wrappers that append the arguments of each tool to
# args.log and its environment to env.log.
readonly PLAIN_PATH="$PATH"
record() {
    local tool
    mkdir -p "$T/bin"
    for tool in "$@"; do
        # shellcheck disable=SC2016 # expanded by the wrapper
        printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$*" >>"%s"\nenv >>"%s"\nexec "%s" "$@"\n' \
            "$T/args.log" "$T/env.log" "$(command -v "$tool")" >"$T/bin/$tool"
        chmod +x "$T/bin/$tool"
    done
}
under_test() { PATH="$T/bin:$PLAIN_PATH" "$@"; }

# stub_start <script> [args...]: starts a Node server that writes its port to its first argument, which
# this function adds, and sets STUB to its address.
stub_start() {
    local script="$1" port="$T/port-$RANDOM" pid
    shift
    node "$script" "$port" "$@" &
    pid=$!
    STUB_PIDS+=("$pid")
    for _ in $(seq 1 100); do
        [[ ! -s "$port" ]] || break
        kill -0 "$pid" 2>/dev/null || die "the stub server exited"
        sleep 0.1
    done
    [[ -s "$port" ]] || die "the stub server did not start within 10 seconds"
    # shellcheck disable=SC2034 # used by the tests
    STUB="http://127.0.0.1:$(cat "$port")"
}

commit() { # repo message [file [text]]
    if [[ -n "${3:-}" ]]; then
        mkdir -p "$1/$(dirname "$3")"
        printf '%s\n' "${4:-$2}" >"$1/$3"
        git -C "$1" add -- "$3"
    fi
    git -C "$1" commit -q --allow-empty -m "$2"
}
