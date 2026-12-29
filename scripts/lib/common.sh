#!/usr/bin/env bash
# Shared helpers for repository scripts. Source this file; do not execute it.
# Enables strict mode and provides log helpers.
#
# From Gameweaver v0.2.0 (9440d00), scripts/lib/common.sh, without the Rust and web helpers.

set -euo pipefail

# Absolute path of the repository root, resolved from this file's location.
GW_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export GW_ROOT

log_info() { printf '\033[36m[info]\033[0m %s\n' "$*"; }
log_ok() { printf '\033[32m[ ok ]\033[0m %s\n' "$*"; }
log_skip() { printf '\033[90m[skip]\033[0m %s\n' "$*"; }
log_warn() { printf '\033[33m[warn]\033[0m %s\n' "$*" >&2; }
log_error() { printf '\033[31m[fail]\033[0m %s\n' "$*" >&2; }

die() {
    log_error "$*"
    exit 1
}

# Fails with a clear message when a command is not on PATH.
require_cmd() {
    command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"
}
