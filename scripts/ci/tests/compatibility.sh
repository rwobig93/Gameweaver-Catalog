#!/usr/bin/env bash
# Tests how the pipeline gets gw-server and what it makes of the answers: scripts/lib/gameweaver.sh,
# check-compatibility.sh and make-index.sh, with a stub registry, a throwaway release key and a shell
# script in place of the program. No network beyond 127.0.0.1.
#
# Usage: scripts/ci/tests/compatibility.sh
# Needs: git, node, curl, minisign 2, tar, on Linux.
#
# The point of these jobs is that they never pass without a check: every case without a usable program
# must end with 1, or with 75 while the other job decides.
# Exit: 0 every check passed; 1 one failed.
# shellcheck source=../../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
# shellcheck source=helpers.sh
source "$GW_ROOT/scripts/ci/tests/helpers.sh"

require_cmd git
require_cmd node
require_cmd curl
require_cmd minisign

readonly REGISTRY="$T/registry"
readonly SNAPSHOT="0.0.0-dev.0123456789ab"
TARGET="$(uname -m)-unknown-linux-musl"
readonly TARGET

#region fixtures
mkdir "$REGISTRY"
stub_start "$GW_ROOT/scripts/ci/tests/stub-packages.mjs" "$REGISTRY"
export GW_GAMEWEAVER_PACKAGES="$STUB/packages"
minisign -G -W -p "$T/release.pub" -s "$T/release.key" >/dev/null
minisign -G -W -p "$T/other.pub" -s "$T/other.key" >/dev/null

# A checkout of its own: the scripts under test, a small catalog and the throwaway key.
readonly CHECKOUT="$T/checkout"
mkdir -p "$CHECKOUT/scripts" "$CHECKOUT/keys" "$CHECKOUT/schemas"
cp -R "$GW_ROOT/scripts/ci" "$GW_ROOT/scripts/lib" "$CHECKOUT/scripts/"
cp "$GW_ROOT/catalog.json" "$CHECKOUT/"
cp "$T/release.pub" "$CHECKOUT/keys/gameweaver-release.pub"
cp "$T/release.pub" "$CHECKOUT/keys/gameweaver-release-next.pub"
printf 'schema\n' >"$CHECKOUT/schemas/game.schema.json"
git init -q -b main "$CHECKOUT"
git -C "$CHECKOUT" add -A
git -C "$CHECKOUT" commit -qm "feat: a"
git init -q --bare "$T/remote.git"
git -C "$CHECKOUT" remote add origin "file://$T/remote.git"
git -C "$CHECKOUT" push -q origin main
SHA="$(git -C "$CHECKOUT" rev-parse HEAD)"

# program <file> [line...]: a program with the catalog commands; the lines run first.
program() {
    local file="$1"
    shift
    {
        printf '#!/bin/bash\n[[ "$1" == catalog ]] || exit 2\n'
        printf '%s\n' "$@"
        # shellcheck disable=SC2016 # expanded by the program
        printf '%s\n' 'case "$2" in' \
            '    --help) ;;' \
            '    validate) echo "ok: from $(env | grep -cvE "^(PATH|LANG|PWD|SHLVL|_)=") other variables" ;;' \
            '    compare) echo "compared" ;;' \
            '    schema) printf "schema\n" >"$3/schemas/game.schema.json" ;;' \
            '    index) printf "index %s\n" "$*" >"$3/index.json" ;;' \
            '    *) exit 2 ;;' \
            'esac'
    } >"$file"
}
# tarball <version> <folder of the registry> <program>
tarball() {
    local name="gameweaver-server-$1-$TARGET"
    mkdir -p "$T/pack/$name/bin" "$REGISTRY/$2"
    cp "$3" "$T/pack/$name/bin/gw-server"
    chmod +x "$T/pack/$name/bin/gw-server"
    tar -czf "$REGISTRY/$2/$name.tar.gz" -C "$T/pack" "$name"
    rm -rf "${T:?}/pack"
    SUM="$(sha256sum "$REGISTRY/$2/$name.tar.gz" | cut -d' ' -f1)"
    SUM_LINE="$SUM  $name.tar.gz"
}
release() { # version program [key]
    local latest="$REGISTRY/generic/gameweaver-latest/stable"
    tarball "$1" "generic/gameweaver/$1" "$2"
    mkdir -p "$latest"
    printf '{"product": "gameweaver", "scope": "release", "version": "%s", "artifacts": {"server-tarball-%s": {"url": "https://example.test/ignored", "sha256": "%s"}}}\n' \
        "$1" "$TARGET" "$SUM" >"$latest/manifest.json"
    minisign -S -s "$T/${3:-release}.key" -m "$latest/manifest.json" -x "$latest/manifest.json.minisig2" >/dev/null
}
snapshot() { # program
    tarball "$SNAPSHOT" "generic/gameweaver-dev/$SNAPSHOT" "$1"
    printf '%s\n' "$SUM_LINE" >"$REGISTRY/generic/gameweaver-dev/$SNAPSHOT/SHA256SUMS"
    # The fuzzy name filter of GitLab also returns packages with a longer name.
    printf '[{"name": "gameweaver-dev-old", "version": "0.0.0-dev.ffffffffffff"}, {"name": "gameweaver-dev", "version": "%s", "status": "default"}]\n' "$SNAPSHOT" >"$REGISTRY/packages.json"
}
compat() { env SECRET_OF_THE_JOB="$SECRET" bash "$CHECKOUT/scripts/ci/check-compatibility.sh" "$1"; }
make_index() { env CI_COMMIT_SHA="$SHA" bash "$CHECKOUT/scripts/ci/make-index.sh" "$T/dist/index.json"; }
SECRET="$(random_value)"

program "$T/good"
printf '#!/bin/bash\nexit 2\n' >"$T/old"
program "$T/refuses" '[[ "$2" != validate ]] || { echo "bad entry" >&2; exit 1; }'
program "$T/breaks" '[[ "$2" != compare ]] || { echo "a key is gone" >&2; exit 1; }'
program "$T/drifts" '[[ "$2" != schema ]] || { echo new >"$3/schemas/game.schema.json"; exit 0; }'
#endregion

#region no release has the commands
release 0.2.0 "$T/old"
printf '[]\n' >"$REGISTRY/packages.json"
check "without any program develop fails" exits_with 1 "MISSING: Gameweaver has no develop snapshot" compat develop
check "it says that nothing checked the catalog" grep -q "so nothing has checked it" "$T/out.log"
check "the release only warns, because develop decides" exits_with 75 "MISSING: the newest Gameweaver release is 0.2.0" compat release
check "no index is made" fails_with "nothing is published" make_index
snapshot "$T/old"
check "a snapshot without the commands fails" exits_with 1 "MISSING: Gameweaver $SNAPSHOT (develop) has no 'gw-server catalog' command" compat develop
snapshot "$T/good"
check "a snapshot with the commands passes" exits_with 0 "Gameweaver $SNAPSHOT (develop) accepts the catalog" compat develop
check "the program sees nothing of the job's environment" grep -q "from 0 other variables" "$T/out.log"
check "without stable the comparison is skipped" grep -q "nothing is published yet" "$T/out.log"
check "the index is made with the snapshot" run make_index
check "for the commit of the pipeline" grep -q -- "--commit $SHA$" "$T/dist/index.json"
snapshot "$T/refuses"
check "a refused catalog blocks" exits_with 1 "refuses the catalog" compat develop
snapshot "$T/good"
printf '%064d  %s\n' 0 "${SUM_LINE#*  }" >"$REGISTRY/generic/gameweaver-dev/$SNAPSHOT/SHA256SUMS"
check "a snapshot with another checksum is refused" fails_with "does not have the expected SHA-256" compat develop
: >"$REGISTRY/generic/gameweaver-dev/$SNAPSHOT/SHA256SUMS"
check "a snapshot without a checksum is refused" fails_with "names no SHA-256" compat develop
#endregion

#region a release has the commands
release 0.3.0 "$T/good"
check "the release passes" exits_with 0 "Gameweaver 0.3.0 (release) accepts the catalog" compat release
check "the index is made with it" run make_index
printf '[]\n' >"$REGISTRY/packages.json"
check "a missing snapshot only warns" exits_with 75 "Not blocking: compat:release decides" compat develop
snapshot "$T/refuses"
check "so does a refusal by develop" exits_with 75 "Not blocking: compat:release decides" compat develop
release 0.3.0 "$T/refuses"
check "a refusal by the release blocks" exits_with 1 "refuses the catalog" compat release
release 0.10.0 "$T/drifts"
check "other schemas only warn" exits_with 75 "schemas/ differs from what Gameweaver 0.10.0 writes" compat release
release 0.3.1 "$T/old"
check "a release that lost the commands leaves it to develop" exits_with 75 "compat:develop decides instead" compat release

git -C "$CHECKOUT" push -q origin main:stable
release 0.3.0 "$T/good"
check "with stable the two are compared" exits_with 0 "^compared$" compat release
release 0.3.0 "$T/breaks"
check "a change that breaks servers blocks" exits_with 1 "would break servers" compat release
#endregion

#region a release that cannot be trusted
release 0.3.0 "$T/good" other
check "a manifest signed with another key is refused" fails_with "no valid signature of a Gameweaver release key" compat release
check "no index is made with it" fails_with "no valid signature" make_index
release 0.3.0 "$T/good"
printf ' \n' >>"$REGISTRY/generic/gameweaver-latest/stable/manifest.json"
check "a changed manifest is refused" fails_with "no valid signature" compat release
release 0.3.0 "$T/good"
printf 'x' >>"$REGISTRY/generic/gameweaver/0.3.0/gameweaver-server-0.3.0-$TARGET.tar.gz"
check "a changed download is refused" fails_with "does not have the expected SHA-256" compat release
rm "$REGISTRY/generic/gameweaver-latest/stable/manifest.json"
check "a missing manifest is an error, not a missing release" fails_with "could not read the manifest" compat release
check "an address without https is refused" fails_with "must be https" env GW_GAMEWEAVER_PACKAGES=http://example.test/packages bash "$CHECKOUT/scripts/ci/check-compatibility.sh" release
#endregion

finish "compatibility"
