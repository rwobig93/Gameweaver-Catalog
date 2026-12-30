#!/usr/bin/env bash
# Finds, downloads and verifies the gw-server that checks the catalog. Source this file after
# common.sh; do not execute it.
#
# Two sources, both in the public package registry of the Gameweaver project on GitLab, read without
# any token:
#   release   the newest release. Its manifest is signed: the signature is checked against
#             keys/gameweaver-release.pub or keys/gameweaver-release-next.pub, and the tarball
#             against the SHA-256 in the manifest
#   develop   the newest develop snapshot. Snapshots are not signed: the tarball is checked against
#             the SHA256SUMS of the same package, which finds a damaged download but trusts the
#             registry and https. Snapshots are deleted after 7 days
# The program runs in jobs without secrets only, and with an empty environment (gameweaver_run).
#
# Env:
#   GW_GAMEWEAVER_PACKAGES   address of the packages API of the Gameweaver project; default below.
#                            Tests set http://127.0.0.1:<port>/...

[[ -z "${GW_GAMEWEAVER_LIB_LOADED:-}" ]] || return 0
GW_GAMEWEAVER_LIB_LOADED=1

# Returned when a source is fine but has no program with the catalog commands.
readonly GW_NO_PROGRAM=3
readonly GW_PACKAGES="${GW_GAMEWEAVER_PACKAGES:-https://gitlab.wobig.tech/api/v4/projects/applications%2Fgameweaver/packages}"
readonly GW_VERSION_PATTERN='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
readonly GW_SNAPSHOT_PATTERN='^0\.0\.0-dev\.[0-9a-f]{12}$'
readonly GW_LARGEST_TARBALL=1073741824

# What the last gameweaver_find found: the version, the address of the tarball without its name, the
# name without .tar.gz and the SHA-256.
FOUND_VERSION=""
FOUND_URL=""
FOUND_NAME=""
FOUND_SUM=""

# gameweaver_get <url> <file> <largest size in bytes>
gameweaver_get() {
    local proto="=https"
    if [[ "$GW_PACKAGES" =~ ^http://127\.0\.0\.1:[0-9]{1,5}(/|$) ]]; then proto="=http"; fi
    curl --disable --silent --show-error --fail --globoff --proto "$proto" \
        --connect-timeout 20 --max-time 900 --retry 3 --retry-delay 2 --max-filesize "$3" --output "$2" "$1"
}

# The target triple of the Linux tarball for this machine.
gameweaver_target() {
    [[ "$(uname -s)" == Linux ]] || die "gw-server is downloaded on Linux only; elsewhere pass a program you built"
    case "$(uname -m)" in
        x86_64) printf 'x86_64-unknown-linux-musl' ;;
        aarch64 | arm64) printf 'aarch64-unknown-linux-musl' ;;
        *) die "Gameweaver has no Linux build for $(uname -m)" ;;
    esac
}

# The lowest Gameweaver version that may use the catalog, which is also the first with the commands.
catalog_min_version() {
    local version
    version="$(sed -n 's/^  "min_server_version": "\([^"]*\)",\{0,1\}$/\1/p' "$GW_ROOT/catalog.json")"
    [[ "$version" =~ $GW_VERSION_PATTERN ]] || die "catalog.json names no min_server_version X.Y.Z"
    printf '%s' "$version"
}

version_at_least() { # version lowest
    [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n 1)" == "$2" ]]
}

# A value of a JSON file, or nothing; the expression is from this file, `a` holds the arguments.
json_value() { # file expression args...
    node -e '
        const [file, expression, ...a] = process.argv.slice(1);
        const d = JSON.parse(require("fs").readFileSync(file, "utf8"));
        const v = new Function("d", "a", `return (${expression});`)(d, a);
        if (v !== undefined && v !== null) process.stdout.write(String(v));
    ' "$@"
}

# Sets FOUND_* to the newest release, or returns GW_NO_PROGRAM when it is older than the commands.
gameweaver_find_release() { # dir
    local base="$GW_PACKAGES/generic/gameweaver-latest/stable" manifest="$1/manifest.json" key verified=0 min target
    require_cmd minisign
    gameweaver_get "$base/manifest.json" "$manifest" 1048576 || die "could not read the manifest of the newest Gameweaver release"
    gameweaver_get "$base/manifest.json.minisig2" "$manifest.minisig2" 65536 || die "could not read the signature of the release manifest"
    for key in gameweaver-release.pub gameweaver-release-next.pub; do
        if minisign -V -q -m "$manifest" -x "$manifest.minisig2" -p "$GW_ROOT/keys/$key" >/dev/null 2>&1; then
            verified=1
            break
        fi
    done
    [[ "$verified" == 1 ]] || die "the release manifest has no valid signature of a Gameweaver release key"
    FOUND_VERSION="$(json_value "$manifest" 'd.product === "gameweaver" && d.scope === "release" ? d.version : ""')"
    [[ "$FOUND_VERSION" =~ $GW_VERSION_PATTERN ]] || die "the signed manifest is not one of a Gameweaver release"
    min="$(catalog_min_version)" || exit 1
    if ! version_at_least "$FOUND_VERSION" "$min"; then
        log_warn "MISSING: the newest Gameweaver release is $FOUND_VERSION; 'gw-server catalog' comes with $min (min_server_version in catalog.json)"
        return "$GW_NO_PROGRAM"
    fi
    target="$(gameweaver_target)" || exit 1
    FOUND_URL="$GW_PACKAGES/generic/gameweaver/$FOUND_VERSION"
    FOUND_NAME="gameweaver-server-$FOUND_VERSION-$target"
    FOUND_SUM="$(json_value "$manifest" 'd.artifacts?.[a[0]]?.sha256' "server-tarball-$target")"
}

# Sets FOUND_* to the newest develop snapshot, or returns GW_NO_PROGRAM when there is none.
gameweaver_find_develop() { # dir
    local target
    gameweaver_get "$GW_PACKAGES?package_type=generic&package_name=gameweaver-dev&order_by=created_at&sort=desc&per_page=20" "$1/packages.json" 1048576 ||
        die "could not list the develop snapshots of Gameweaver"
    # The name filter is fuzzy, so match exactly.
    FOUND_VERSION="$(json_value "$1/packages.json" 'd.find((p) => p.name === "gameweaver-dev" && p.status !== "pending_destruction")?.version')"
    if [[ -z "$FOUND_VERSION" ]]; then
        log_warn "MISSING: Gameweaver has no develop snapshot (they are deleted after 7 days); a pipeline on its develop branch makes one"
        return "$GW_NO_PROGRAM"
    fi
    [[ "$FOUND_VERSION" =~ $GW_SNAPSHOT_PATTERN ]] || die "unexpected version of the develop snapshot"
    target="$(gameweaver_target)" || exit 1
    FOUND_URL="$GW_PACKAGES/generic/gameweaver-dev/$FOUND_VERSION"
    FOUND_NAME="gameweaver-server-$FOUND_VERSION-$target"
    gameweaver_get "$FOUND_URL/SHA256SUMS" "$1/SHA256SUMS" 1048576 ||
        die "the develop snapshot $FOUND_VERSION has no SHA256SUMS; it may still be uploading"
    FOUND_SUM="$(awk -v n="$FOUND_NAME.tar.gz" '$2 == n { print $1 }' "$1/SHA256SUMS")"
}

# gameweaver_fetch release|develop <dir>: puts the verified program at <dir>/gw-server and its version
# in FOUND_VERSION. Callers test the result, which turns `set -e` off in here, so every step names its
# own failure. Ends the script when something is wrong with the source, and returns GW_NO_PROGRAM,
# after a line that starts with MISSING, when there is no program with the catalog commands.
gameweaver_fetch() {
    local source="$1" dir="$2" tarball member
    require_cmd curl
    require_cmd node
    [[ "$GW_PACKAGES" == https://* || "$GW_PACKAGES" =~ ^http://127\.0\.0\.1:[0-9]{1,5}(/|$) ]] ||
        die "GW_GAMEWEAVER_PACKAGES must be https"
    mkdir -p "$dir"
    case "$source" in
        release) gameweaver_find_release "$dir" || return "$?" ;;
        develop) gameweaver_find_develop "$dir" || return "$?" ;;
        *) die "gameweaver_fetch: unknown source $source" ;;
    esac
    [[ "$FOUND_SUM" =~ ^[0-9a-f]{64}$ ]] || die "Gameweaver $FOUND_VERSION names no SHA-256 for $FOUND_NAME.tar.gz"
    tarball="$dir/server.tar.gz"
    gameweaver_get "$FOUND_URL/$FOUND_NAME.tar.gz" "$tarball" "$GW_LARGEST_TARBALL" || die "could not download $FOUND_NAME.tar.gz"
    [[ "$(sha256sum "$tarball" | cut -d' ' -f1)" == "$FOUND_SUM" ]] || die "$FOUND_NAME.tar.gz does not have the expected SHA-256"

    # Only the program is unpacked, to a path of ours.
    member="$(tar -tzf "$tarball" | grep -E '^(\./)?[^/]+/(bin/)?gw-server$')" || die "$FOUND_NAME.tar.gz holds no gw-server"
    [[ "$(wc -l <<<"$member")" -eq 1 ]] || die "$FOUND_NAME.tar.gz holds more than one gw-server"
    tar -xzOf "$tarball" "$member" >"$dir/gw-server" || die "could not unpack $FOUND_NAME.tar.gz"
    chmod 0755 "$dir/gw-server"
    if ! gameweaver_run "$dir/gw-server" catalog --help >/dev/null 2>&1; then
        log_warn "MISSING: Gameweaver $FOUND_VERSION ($source) has no 'gw-server catalog' command; the change that adds it is not in that build"
        return "$GW_NO_PROGRAM"
    fi
    log_ok "Gameweaver $FOUND_VERSION ($source): checksum verified, has the catalog commands"
}

# Runs the program with nothing of the job's environment, so no token reaches it.
gameweaver_run() { # program args...
    env -i PATH=/usr/bin:/bin LANG=C.UTF-8 "$@"
}

# export_tree <commit> <new dir>: the content of a commit as servers download it.
export_tree() {
    mkdir "$2"
    git -C "$GW_ROOT" archive --format=tar "$1" | tar -xf - -C "$2"
}
