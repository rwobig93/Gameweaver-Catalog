#!/usr/bin/env bash
# Keeps the images of all jobs pinned by digest.
#
# Usage: scripts/ci/pin-images.sh check
#        scripts/ci/pin-images.sh update [NAME=REF ...]
#        scripts/ci/pin-images.sh copy REF
#   check    offline: every entry of .gitlab/image-pins.env is name:tag@sha256:<64 hex> on our own
#            registry, the block in .gitlab-ci.yml equals the file, and no pipeline file names an image
#            or a service in another way than through these variables
#   update   resolves the digest of each entry's name:tag again and rewrites both files. NAME=REF moves
#            an entry to a new name:tag, for example PIPELINE_IMAGE_DIGEST=<our registry>/pipeline-web:1.5.0.
#            Needs docker buildx; no image is pulled
#   copy     copies a version of GitLab's secret scanner, for example
#            registry.gitlab.com/security-products/secrets:7.45.0, to the registry of this project and
#            points SECRETS_IMAGE at the copy. GitLab rebuilds a version and deletes the build before it,
#            so a pin on their registry stops working. The tag of a copy ends in the start of its
#            digest: a later copy never replaces it. Needs docker buildx and a docker login that may push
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
readonly OWN_REGISTRY="registry.gitlab.wobig.tech"
readonly SCANNER_SOURCE="registry.gitlab.com/security-products/secrets"
readonly SCANNER_COPY="$OWN_REGISTRY/applications/gameweaver-catalog/secrets"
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
        elif [[ "${PINS[$name]}" != "$OWN_REGISTRY"/* ]]; then
            log_error "$name is not on $OWN_REGISTRY, where no one else can delete it: ${PINS[$name]}"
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

# digest_of <name:tag or name@digest>
digest_of() {
    local digest
    digest="$(docker buildx imagetools inspect "$1" | awk '/^Digest:/ && !seen { print $2; seen = 1 }')"
    [[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]] || die "could not resolve a digest for $1"
    printf '%s\n' "$digest"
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
        digest="$(digest_of "$ref")" || exit 1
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

cmd_copy() {
    local ref="${1:-}" digest copy hex
    [[ "$ref" =~ ^$SCANNER_SOURCE:[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "not $SCANNER_SOURCE:<X.Y.Z>: $ref"
    require_cmd docker
    digest="$(digest_of "$ref")" || exit 1
    hex="${digest#sha256:}"
    copy="$SCANNER_COPY:${ref##*:}-${hex:0:12}"
    docker buildx imagetools create --tag "$copy" "$SCANNER_SOURCE@$digest" || die "could not copy $ref"
    [[ "$(digest_of "$copy")" == "$digest" ]] || die "$copy is not the image $digest"
    log_ok "copied $ref to $copy"
    cmd_update "SECRETS_IMAGE=$copy"
}

case "${1:-}" in
    check) cmd_check ;;
    update)
        shift
        cmd_update "$@"
        ;;
    copy)
        shift
        cmd_copy "$@"
        ;;
    *) die "usage: scripts/ci/pin-images.sh check | update [NAME=REF ...] | copy REF" ;;
esac
