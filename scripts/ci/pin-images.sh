#!/usr/bin/env bash
# Keeps the images of all jobs pinned by digest.
#
# Usage: scripts/ci/pin-images.sh check
#        scripts/ci/pin-images.sh update [NAME=REF ...]
#   check    offline: every entry of .gitlab/image-pins.env is name:tag@sha256:<64 hex>, the block in
#            .gitlab-ci.yml equals the file, and no pipeline file names an image or a service in
#            another way than through these variables
#   update   resolves the digest of each entry's name:tag again and rewrites both files. NAME=REF moves
#            an entry to a new name:tag, for example SECRETS_IMAGE=registry.example/secrets:7.45.0.
#            Needs docker buildx; no image is pulled
#
# .gitlab/image-pins.env is the source. GitLab needs the values as YAML variables, because it resolves
# `image:` before any script runs.
#
# After Gameweaver v0.2.0 (9440d00), scripts/ci/pin-images.sh, reduced to what is needed here.
# Exit: 0 ok; 1 a mismatch, a rejected argument or a failed lookup.
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

readonly ENV_FILE="$GW_ROOT/.gitlab/image-pins.env"
readonly ROOT_CI="$GW_ROOT/.gitlab-ci.yml"
readonly BEGIN_MARK="  # image-pins:begin (generated from .gitlab/image-pins.env by scripts/ci/pin-images.sh)"
readonly END_MARK="  # image-pins:end"
readonly NAMES=(PIPELINE_IMAGE_DIGEST SECRETS_IMAGE)
readonly UNPINNED='[a-z0-9][a-z0-9./_-]*:[A-Za-z0-9._-]+'
declare -A PINS=()

load_pins() {
    local line name
    while IFS= read -r line || [[ -n "$line" ]]; do
        name="${line%%=*}"
        [[ " ${NAMES[*]} " == *" $name "* ]] || die "unknown entry in .gitlab/image-pins.env: $name"
        PINS[$name]="${line#*=}"
    done <"$ENV_FILE"
    for name in "${NAMES[@]}"; do
        [[ -n "${PINS[$name]:-}" ]] || die ".gitlab/image-pins.env has no $name"
    done
}

yaml_block() {
    local name
    printf '%s\n' "$BEGIN_MARK"
    for name in "${NAMES[@]}"; do printf '  %s: %s\n' "$name" "${PINS[$name]}"; done
    printf '%s\n' "$END_MARK"
}

cmd_check() {
    load_pins
    local name failed=0 file found
    for name in "${NAMES[@]}"; do
        if [[ ! "${PINS[$name]}" =~ ^$UNPINNED@sha256:[0-9a-f]{64}$ ]]; then
            log_error "$name is not name:tag@sha256:<digest>: ${PINS[$name]}"
            failed=1
        fi
    done
    if [[ "$(awk -v b="$BEGIN_MARK" -v e="$END_MARK" '$0 == b { on = 1 } on { print } $0 == e { on = 0 }' "$ROOT_CI")" != "$(yaml_block)" ]]; then
        log_error "the pin block in .gitlab-ci.yml differs from .gitlab/image-pins.env; run scripts/ci/pin-images.sh update"
        failed=1
    fi
    for file in "$ROOT_CI" "$GW_ROOT"/.gitlab/ci/*.yml; do
        # shellcheck disable=SC2016 # the variable names are matched literally
        found="$(grep -nE '(^|[^A-Za-z0-9_-])(image|services)["'\'']?[[:space:]]*:' "$file" | grep -vE '^[0-9]+:[[:space:]]*#' |
            grep -vE '^[0-9]+:  image: \$(PIPELINE_IMAGE_DIGEST|SECRETS_IMAGE)$' || true)"
        if [[ -n "$found" ]]; then
            log_error "${file#"$GW_ROOT"/} names an image that is not one of the pinned variables: $found"
            failed=1
        fi
        found="$(grep -nE '^  (PIPELINE_IMAGE_DIGEST|SECRETS_IMAGE):|^ {3,}(PIPELINE_IMAGE_DIGEST|SECRETS_IMAGE):' "$file" || true)"
        if [[ "$file" != "$ROOT_CI" && -n "$found" ]]; then
            log_error "${file#"$GW_ROOT"/} sets a pinned variable: $found"
            failed=1
        fi
    done
    [[ "$failed" -eq 0 ]] || die "the images are not pinned"
    log_ok "every job runs on an image pinned by digest"
}

cmd_update() {
    load_pins
    local arg name ref digest tmp block
    for arg in "$@"; do
        name="${arg%%=*}"
        ref="${arg#*=}"
        [[ " ${NAMES[*]} " == *" $name "* && "$ref" =~ ^$UNPINNED$ ]] || die "not NAME=name:tag: $arg"
        PINS[$name]="$ref"
    done
    require_cmd docker
    for name in "${NAMES[@]}"; do
        ref="${PINS[$name]%%@*}"
        digest="$(docker buildx imagetools inspect "$ref" | awk '/^Digest:/ && !seen { print $2; seen = 1 }')"
        [[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]] || die "could not resolve a digest for $ref"
        PINS[$name]="$ref@$digest"
        log_info "$name: ${PINS[$name]}"
    done
    for name in "${NAMES[@]}"; do printf '%s=%s\n' "$name" "${PINS[$name]}"; done >"$ENV_FILE"
    tmp="$(mktemp)"
    block="$(yaml_block)"
    awk -v b="$BEGIN_MARK" -v e="$END_MARK" -v block="$block" '
        $0 == b { print block; skipping = 1; next }
        skipping { if ($0 == e) skipping = 0; next }
        { print }
    ' "$ROOT_CI" >"$tmp"
    cat "$tmp" >"$ROOT_CI"
    rm -f "${tmp:?}"
    cmd_check
}

case "${1:-}" in
    check) cmd_check ;;
    update)
        shift
        cmd_update "$@"
        ;;
    *) die "usage: scripts/ci/pin-images.sh check | update [NAME=REF ...]" ;;
esac
