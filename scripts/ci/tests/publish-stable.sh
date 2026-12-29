#!/usr/bin/env bash
# Tests scripts/ci/publish-stable.sh with throwaway keys and local bare repositories. No network, no
# real key; nothing outside a temporary directory is written.
#
# Usage: scripts/ci/tests/publish-stable.sh
# Needs: git, node, minisign 2.
#
# Cases: the first publish; a rerun; the next one and the weekly one; a commit that is not the head of
# main, before and during the job; stable moving during the job; no key, half a key, another key, a
# wrong password; an index that does not fit; a refused, interrupted and unanswered push and the retry
# after each; a broken stable; refused settings; the login for the push. Last, no secret is in the
# arguments, environment or output of any program, and no file is left behind.
# Exit: 0 every check passed; 1 one failed.
# shellcheck source=../../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
# shellcheck source=helpers.sh
source "$GW_ROOT/scripts/ci/tests/helpers.sh"

require_cmd git
require_cmd node
require_cmd minisign

readonly PUBLISH="$GW_ROOT/scripts/ci/publish-stable.sh"
record git node minisign

#region fixtures
PASSWORD="$(random_value)"
JOB_TOKEN="$(random_value)"
new_key() { # name
    printf '%s\n%s\n' "$PASSWORD" "$PASSWORD" | (umask 0077 && minisign -G -p "$T/$1.pub" -s "$T/$1.key" >/dev/null 2>&1) ||
        die "could not make a throwaway key"
}
new_key current
new_key other
secret() { sed -n 2p "$T/$1.key"; }

# world <name>: a remote with one commit on main, and the clone that makes more.
world() {
    REMOTE="$T/$1/remote.git"
    SOURCE="$T/$1/source"
    mkdir "$T/$1"
    git init -q --bare -b main "$REMOTE"
    git init -q -b main "$SOURCE"
    git -C "$SOURCE" remote add origin "file://$REMOTE"
    mkdir -p "$SOURCE/keys"
    cp "$T/current.pub" "$SOURCE/keys/catalog-signing.pub"
    printf '{\n  "format": "gameweaver-catalog-repository",\n  "schema_version": 1,\n  "min_server_version": "0.3.0"\n}\n' >"$SOURCE/catalog.json"
    git -C "$SOURCE" add -A
    # The two names sort differently as slugs and as paths.
    commit "$SOURCE" "feat: alpha" games/alpha/game.json
    commit "$SOURCE" "feat: alpha two" games/alpha-2/game.json
    to_main
}
# Pushes the clone and makes the index that publish:index would hand over.
to_main() {
    git -C "$SOURCE" push -q origin main
    SHA="$(git -C "$SOURCE" rev-parse HEAD)"
    index_of "$SHA" "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
index_of() { # commit created-at
    rm -rf "${T:?}/tree"
    mkdir "$T/tree"
    git -C "$SOURCE" archive "$1" | tar -xf - -C "$T/tree"
    INDEX="$T/index-$1.json"
    node "$GW_ROOT/scripts/ci/tests/make-index.mjs" "$T/tree" "$1" "$2" "$INDEX"
}
# The job, with a directory for temporary files of its own.
mkdir "$T/tmp"
# shellcheck disable=SC2016 # expanded by the inner shell, whose process becomes the script
publish() { # [NAME=value...]
    under_test env TMPDIR="$T/tmp" CI_COMMIT_SHA="$SHA" CI_PIPELINE_ID=7 CI_JOB_TOKEN="$JOB_TOKEN" GW_GIT_REMOTE="file://$REMOTE" \
        GW_CATALOG_MINISIGN_SECRET_KEY="$(secret current)" GW_CATALOG_MINISIGN_PASSWORD="$PASSWORD" "$@" \
        bash -c 'printf "%s" "$$" >"$1"; exec bash "$2" "$3"' job "$T/job.pid" "$PUBLISH" "$INDEX"
}
stable() { git -C "$REMOTE" rev-parse --quiet --verify refs/heads/stable || printf 'none'; }
published() { # field
    git -C "$REMOTE" show stable:index.json | node -e 'process.stdout.write(String(JSON.parse(require("fs").readFileSync(0, "utf8"))[process.argv[1]]))' "$1"
}
clean() { [[ -z "$(ls -A "$T/tmp")" ]]; }
# stable holds the files of the commit plus a valid index with the given sequence.
holds() { # commit sequence
    local got="$T/got"
    rm -rf "${got:?}"
    mkdir "$got"
    git -C "$REMOTE" archive stable | tar -xf - -C "$got"
    minisign -V -q -m "$got/index.json" -x "$got/index.json.minisig2" -p "$T/current.pub" >/dev/null || return 1
    [[ "$(published sequence)" == "$2" && "$(published commit)" == "$1" ]] || return 1
    node "$GW_ROOT/scripts/ci/tests/make-index.mjs" "$got" "$1" x "$T/expected.json"
    # Everything but the sequence and the time is what an index of these files says.
    diff <(sed -e '/"sequence"/d' -e '/"created_at"/d' "$got/index.json") \
        <(node -e '
            const d = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
            d.files = d.files.filter((f) => !f.path.startsWith("index.json"));
            process.stdout.write(`${JSON.stringify(d, null, 2)}\n`);
        ' "$T/expected.json" | sed -e '/"sequence"/d' -e '/"created_at"/d') >/dev/null
}
# refused <pattern> [NAME=value...]: the job fails with the message, stable stays, nothing is left.
refused() {
    local before pattern="$1"
    shift
    before="$(stable)"
    fails_with "$pattern" publish "$@" && [[ "$(stable)" == "$before" ]] && clean
}
# passes_without <pattern> [NAME=value...]: the job passes with the message and stable stays.
passes_without() {
    local before pattern="$1"
    shift
    before="$(stable)"
    exits_with 0 "$pattern" publish "$@" && [[ "$(stable)" == "$before" ]] && clean
}
# during <tool> <argument> <action>: replaces the wrapper of a tool by one that runs the action when the
# argument is there; `real` in the action is the tool with the same arguments.
during() {
    local real
    real="$(PATH="$PLAIN_PATH" command -v "$1")"
    cp "$T/bin/$1" "$T/wrapper-$1"
    # shellcheck disable=SC2016 # expanded by the wrapper
    printf '#!/usr/bin/env bash\nreal() { "%s" "$@"; }\nif [[ " $* " == *" %s "* ]]; then\n%s\nfi\nexec "%s" "$@"\n' \
        "$real" "$2" "$3" "$T/wrapper-$1" >"$T/bin/$1"
}
normal() { cp "$T/wrapper-$1" "$T/bin/$1"; }
#endregion

#region publish
world normal
check "the first publish succeeds" run publish
check "stable holds the files, index and signature with sequence 1" holds "$SHA" 1
check "its commit has no parent" test "$(git -C "$REMOTE" rev-list --count stable)" = 1
check "its message names the source" grep -qx "Source: $SHA" <<<"$(git -C "$REMOTE" log -1 --format=%B stable)"
check "main is untouched" test "$(git -C "$REMOTE" rev-parse main)" = "$SHA"
check "no temporary file is left" clean
check "a rerun publishes nothing" passes_without "already holds this index as sequence 1"

FIRST="$(stable)"
commit "$SOURCE" "feat: beta" games/beta/game.json
git -C "$SOURCE" rm -q games/alpha-2/game.json
commit "$SOURCE" "fix: alpha" games/alpha/game.json
to_main
check "the second publish succeeds" run publish
check "stable holds the new files with sequence 2" holds "$SHA" 2
check "it is one commit on top of the first" test "$(git -C "$REMOTE" rev-parse stable^)" = "$FIRST"

index_of "$SHA" "$(date -u -d "@$(($(date +%s) + 60))" +%Y-%m-%dT%H:%M:%SZ)"
check "the weekly run signs the same commit again" run publish
check "it has sequence 3" holds "$SHA" 3
#endregion

#region commits that are not the head
OLD_SHA="$SHA" OLD_INDEX="$INDEX"
commit "$SOURCE" "fix: newer" games/beta/game.json
to_main
NEW_SHA="$SHA" NEW_INDEX="$INDEX"
SHA="$OLD_SHA" INDEX="$OLD_INDEX"
check "a stale commit publishes nothing and passes" passes_without "main is at ${NEW_SHA:0:12} by now"
check "even without a key" passes_without "main is at" GW_CATALOG_MINISIGN_SECRET_KEY=
SHA="$NEW_SHA" INDEX="$NEW_INDEX"

commit "$SOURCE" "fix: during" games/beta/game.json
during minisign -S "git -C '$SOURCE' push -q origin main"
check "a commit that becomes stale while it is signed is not published" passes_without "by now, so ${NEW_SHA:0:12} is not published"
normal minisign
to_main

during minisign -S "git -C '$REMOTE' update-ref refs/heads/stable '$FIRST'"
check "a stable that moves during the job is an error" fails_with "stable moved to ${FIRST:0:12}" publish
normal minisign
check "it stays where it moved to" test "$(stable)" = "$FIRST"
check "a retry succeeds" run publish
check "with the sequence after the one it found" holds "$SHA" 2
#endregion

#region keys
commit "$SOURCE" "fix: keys" games/beta/game.json
to_main
check "a missing key fails and leaves stable alone" refused "GW_CATALOG_MINISIGN_PASSWORD is not set" GW_CATALOG_MINISIGN_SECRET_KEY=
check "a missing password does too" refused "GW_CATALOG_MINISIGN_PASSWORD is not set" GW_CATALOG_MINISIGN_PASSWORD=
check "another key is refused" refused "the key in CI is not the current one" "GW_CATALOG_MINISIGN_SECRET_KEY=$(secret other)"
check "a wrong password is refused" refused "minisign could not sign the index" "GW_CATALOG_MINISIGN_PASSWORD=x$PASSWORD"
check "a key file instead of its second line is refused" refused "not a single base64 line" "GW_CATALOG_MINISIGN_SECRET_KEY=$(cat "$T/current.key")"
check "a damaged key is refused" refused "minisign could not sign the index" "GW_CATALOG_MINISIGN_SECRET_KEY=$(secret current | cut -c1-40)"
#endregion

#region index
GOOD="$INDEX"
broken() { # sed-expression
    INDEX="$T/broken.json"
    sed "$1" "$GOOD" >"$INDEX"
    ! cmp -s "$INDEX" "$GOOD" || die "the test did not change the index: $1"
}
broken 's/"sha256": "[0-9a-f]\{4\}/"sha256": "0000/'
check "an index with other hashes is refused" refused "the index does not match the files"
broken 's/"size": /"size": 1/'
check "an index with other sizes is refused" refused "the index does not match the files"
broken 's|"path": "catalog.json"|"path": "catalog2.json"|'
check "an index with another file name is refused" refused "the index does not match the files: catalog2.json"
broken "s/$SHA/$OLD_SHA/"
check "an index of another commit is refused" refused "the index is for commit"
broken 's/"slug": "beta"/"slug": "gamma"/'
check "an index with another game is refused" refused "the games of the index"
broken 's/^  "sequence": 1,$/  "sequence": 1,\n  "sequence": 1,/'
check "an index with a duplicate key is refused" refused "not in the form gw-server writes"
broken 's/"created_at": "20/"created_at": "21/'
check "an index from the future is refused" refused "created_at is not a time in the past"
INDEX="$T/none.json"
check "a missing index is refused" refused "not a regular file"
INDEX="$GOOD"
#endregion

#region push
printf '#!/bin/sh\necho "GitLab: You are not allowed to push code to protected branches on this project." >&2\nexit 1\n' >"$REMOTE/hooks/pre-receive"
chmod +x "$REMOTE/hooks/pre-receive"
# The script turns hooks off for its own git, which over file:// also reaches the remote side.
git -C "$REMOTE" config core.hooksPath "$REMOTE/hooks"
check "a refused push fails with a hint" refused "must be a Maintainer"
rm "$REMOTE/hooks/pre-receive"

during git push "kill -TERM \"\$(cat '$T/job.pid')\"; exit 1"
before="$(stable)"
check "a job canceled before the push ends with 143" exits_with 143 "signed index.json" publish
check "stable is unchanged" test "$(stable)" = "$before"
check "the key and all other temporary files are gone" clean
normal git
during minisign -S "ls '$T/tmp'/*/key/catalog.key >'$T/key-seen'; kill -TERM \"\$(cat '$T/job.pid')\"; exit 1"
check "a job canceled while signing ends with 143" exits_with 143 "" publish
check "stable is unchanged as well" test "$(stable)" = "$before"
check "the key was there while signing" test -s "$T/key-seen"
check "it is gone afterward" clean
normal minisign

# shellcheck disable=SC2016 # expanded by the wrapper
during git push 'real "$@"; echo "fatal: the remote end hung up unexpectedly" >&2; exit 128'
check "a push whose answer is lost counts as done" exits_with 0 "the answer to the push was lost" publish
check "stable has it" holds "$SHA" 3
normal git
check "a retry after it publishes nothing" passes_without "already holds this index as sequence 3"
#endregion

#region stable and settings
commit "$SOURCE" "feat: index on main" index.json
to_main
check "an index on main is refused" refused "belong on stable only"
git -C "$SOURCE" rm -q index.json
commit "$SOURCE" "fix: drop it"
to_main

check "the test remote is refused in a job with an environment" refused "it is for the tests only" CI_ENVIRONMENT_NAME=production
for url in "$REMOTE" https://example.test/x.git "file://$REMOTE --upload-pack=x" ssh://example.test/x; do
    check "the test remote $(basename "$url") is refused" refused "must be a file:// address" GW_GIT_REMOTE="$url"
done
for url in http://git.invalid https://user@git.invalid "https://git.invalid/?x"; do
    check "the server $url is refused" refused "must be an https URL" GW_GIT_REMOTE= CI_SERVER_URL="$url" CI_PROJECT_PATH=group/catalog
done
check "a short commit is refused" refused "must be a full commit hash" CI_COMMIT_SHA="${SHA:0:12}"

# What git would send: the first command of the job is replaced by questions for a login.
# shellcheck disable=SC2016 # expanded by the wrapper
during git ls-remote '
for host in git.invalid other.invalid; do
    printf "protocol=https\nhost=%s\n\n" "$host" | real -C "$2" credential fill >"'"$T"'/login-$host" 2>/dev/null || true
done
exit 1'
check "the job stops when the server does not answer" refused "could not list the branches of https://git.invalid/group/catalog.git" \
    GW_GIT_REMOTE= CI_SERVER_URL=https://git.invalid CI_PROJECT_PATH=group/catalog
check "git logs in to the GitLab server with the job token" grep -qxF "password=$JOB_TOKEN" "$T/login-git.invalid"
check "and to no other server" not test -s "$T/login-other.invalid"
normal git

git -C "$SOURCE" push -q --force origin "$FIRST^{tree}:refs/tags/tree" 2>/dev/null || true
EMPTY="$(git -C "$REMOTE" commit-tree -m "by hand" -p "$(stable)" "$(git -C "$REMOTE" mktree </dev/null)")"
git -C "$REMOTE" update-ref refs/heads/stable "$EMPTY"
check "a stable without an index is not overwritten" refused "stable has no index.json"
#endregion

#region secrets
hidden() { # value file...
    local value="$1"
    shift
    not grep -qF -- "$value" "$@"
}
for file in "$T/all.log" "$T/args.log"; do
    check "$(basename "$file") is not empty" test -s "$file"
    check "$(basename "$file") holds no key" hidden "$(secret current)" "$file"
    check "$(basename "$file") holds no password" hidden "$PASSWORD" "$file"
    check "$(basename "$file") holds no job token" hidden "$JOB_TOKEN" "$file"
done
check "no program gets the key in its environment" hidden "$(secret current)" "$T/env.log"
check "no program gets the password in its environment" hidden "$PASSWORD" "$T/env.log"
#endregion

finish "publish-stable"
