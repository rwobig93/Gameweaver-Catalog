#!/usr/bin/env bash
# Guards the environments that hold secrets: a job that declares one can read its variables.
#   production  the key that signs the catalog
#   github      WT_GITHUB_MIRROR_TOKEN, which can write to every repository of its GitHub account
# Run by lint:ci-config on every pipeline; deny by default.
#
# Usage: scripts/ci/check-environment-scope.sh [<root pipeline file>]
#   default .gitlab-ci.yml; the files it includes with `local:` are checked with it
#
# Allowed jobs: publish:stable (production) and mirror:github (github). Both run on pushes to main and
# on its schedule, declare `action: access`, name the pinned image, use no cache, start from a fresh
# clone and cannot be interrupted.
#
# Fails when:
#   - an include is not `local:` (a remote or project include could redefine a job unseen)
#   - any other job or template declares an environment whose name is production or github, is not a
#     literal, or holds a variable; writes the environment in a form this script cannot read;
#     mentions "production" at all; or mentions one of the secret variables
#   - `default` or a global key gives every job a script, hook, image, service or cache, or a variable
#     that makes a program load other code is set
#   - an allowed job is missing, defined more than once, is named by another block other than as
#     `- job: <name>` in needs (extends, !reference, an anchor), or uses anchors, merges or
#     !reference itself
#   - an allowed job does not declare its environment exactly, its rules are anything but the one rule,
#     or one of the settings above is not there
#   - an allowed job contains `when:` (manual, delayed, always ...), `only:`, `except:` or
#     `trigger:`, or extends a template that is unknown or sets rules, when, only, except,
#     environment, scripts or extends
#
# The pipeline image has no YAML parser, so this reads the files as text in the repository's own
# style (two-space indentation, one top-level key per job); anything it cannot read that way fails.
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/check-environment-scope.sh, changed for the two jobs
# here and stricter about their settings.
# Exit: 0 the environments are confined; 1 a violation (each one is printed).
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

readonly PRODUCTION_JOBS=(publish:stable)
readonly GITHUB_JOBS=(mirror:github)
readonly SECRETS=(GW_CATALOG_MINISIGN_SECRET_KEY GW_CATALOG_MINISIGN_PASSWORD WT_GITHUB_MIRROR_TOKEN)
readonly ALLOWED=("${PRODUCTION_JOBS[@]}" "${GITHUB_JOBS[@]}")
declare -A KIND
for job in "${PRODUCTION_JOBS[@]}"; do KIND[$job]=signing; done
for job in "${GITHUB_JOBS[@]}"; do KIND[$job]=GitHub; done
# shellcheck disable=SC2016 # the texts are matched literally
{
    # The only rule an allowed job may have.
    readonly MAIN_RULE='- if: ($CI_PIPELINE_SOURCE == "push" || $CI_PIPELINE_SOURCE == "schedule") && $CI_COMMIT_BRANCH == "main"'
    # Lines an allowed job must have.
    readonly SETTINGS=('  image: $PIPELINE_IMAGE_DIGEST' '  interruptible: false' '  cache: []' '    GIT_STRATEGY: clone')
}

FAILED=0
violation() {
    log_error "$1"
    FAILED=1
}

# listed <name> <list...>
listed() {
    local name="$1" item
    shift
    for item in "$@"; do [[ "$name" == "$item" ]] && return 0; done
    return 1
}

# The environment lines an allowed job must have.
job_environment() {
    local name=production
    if listed "$1" "${GITHUB_JOBS[@]}"; then name=github; fi
    printf '  environment:\n    name: %s\n    action: access' "$name"
}

# Writes "<file>\t<block>\t<line>" for every non-comment, non-blank line inside a top-level block.
blocks() { # file...
    awk '
        FNR == 1 { block = "" }
        /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
        /^[^[:space:]]/ {
            block = $0
            sub(/[[:space:]]+#.*$/, "", block)
            if (block !~ /:/) { print FILENAME "\t?\t" $0; next }
            sub(/:([[:space:]].*)?$/, "", block)
            gsub(/^["\x27]|["\x27]$/, "", block)
            print FILENAME "\t" block "\t" $0
            next
        }
        { print FILENAME "\t" block "\t" $0 }
    ' "$@"
}

main() {
    local root="${1:-.gitlab-ci.yml}"
    cd "$GW_ROOT" || exit 1
    [[ -f "$root" ]] || die "no $root"

    local files=("$root") line include
    while IFS= read -r line; do
        include="$(sed -n 's/^[[:space:]]*-[[:space:]]*local:[[:space:]]*\([^[:space:]#]*\).*$/\1/p' <<<"$line")"
        include="${include#/}"
        [[ -n "$include" ]] || continue
        [[ -f "$include" ]] || die "$root includes $include, which does not exist"
        files+=("$include")
    done < <(sed -n '/^include:/,/^[^[:space:]#]/p' "$root" | grep -E '^[[:space:]]+-')
    local f
    for f in "${files[@]}"; do
        if grep -Eq '^[[:space:]]*-?[[:space:]]*(remote|project|component|template):' "$f"; then
            violation "$f has an include that is not local"
        fi
    done
    if grep -Eq '^[[:space:]]+-?[[:space:]]*(template|file|ref):' < <(sed -n '/^include:/,/^[^[:space:]#]/p' "$root"); then
        violation "$root has a non-local include"
    fi

    local all
    all="$(blocks "${files[@]}")"
    if grep -q $'\t?\t' <<<"$all"; then
        violation "unreadable top-level line: $(grep $'\t?\t' <<<"$all" | head -n 1 | cut -f1,3)"
    fi

    local file block text name bare env_indent=-1 env_block="" indent
    while IFS=$'\t' read -r file block text; do
        [[ "$block" == "?" ]] && continue
        bare="${text#"${text%%[![:space:]]*}"}"
        if ! listed "$block" "${PRODUCTION_JOBS[@]}" && [[ "${text,,}" == *production* ]]; then
            violation "$file: $block mentions production: $bare"
        fi
        # What reaches every job would also reach the allowed ones.
        if [[ "$block" =~ ^(before_script|after_script|hooks|image|services|cache)$ ]] ||
            [[ "$block" == default && "$text" =~ ^\ \ (before_script|after_script|hooks|image|services|cache|id_tokens|secrets): ]]; then
            violation "$file: $bare applies to every job; set it per job"
        fi
        if [[ "$text" =~ (BASH_ENV|LD_PRELOAD|LD_LIBRARY_PATH|NODE_OPTIONS|GIT_CONFIG|GIT_SSH) ]]; then
            violation "$file: $block sets ${BASH_REMATCH[1]}, which can make a program load other code"
        fi
        for name in "${SECRETS[@]}"; do
            if [[ "$text" == *"$name"* ]]; then violation "$file: $block mentions $name; the scripts read it themselves"; fi
        done
        # A quoted key, a flow mapping or a space before the colon.
        if [[ "$text" =~ (^|[^A-Za-z0-9_-])environment[\"\']?[[:space:]]*: && ! "$text" =~ ^[[:space:]]+environment:([[:space:]]|$) ]]; then
            violation "$file: $block has an environment this check cannot read: $bare"
        fi
        listed "$block" "${ALLOWED[@]}" && continue
        indent="${text%%[![:space:]]*}"
        if [[ "$block" != "$env_block" || ${#indent} -le $env_indent ]]; then
            env_indent=-1
            env_block=""
        fi
        if [[ "$text" =~ ^([[:space:]]+)environment:[[:space:]]*$ ]]; then
            env_indent=${#BASH_REMATCH[1]}
            env_block="$block"
        elif [[ "$text" =~ ^[[:space:]]+environment:[[:space:]]+(.*)$ ]]; then
            check_name "$file" "$block" "${BASH_REMATCH[1]}"
        elif [[ "$env_indent" -ge 0 && "$text" =~ ^[[:space:]]+name:[[:space:]]*(.*)$ ]]; then
            check_name "$file" "$block" "${BASH_REMATCH[1]}"
        elif [[ "$env_indent" -ge 0 && ! "$text" =~ ^[[:space:]]+[a-z_]+:([[:space:]]|$) ]]; then
            violation "$file: $block has an environment this check cannot read: $bare"
        fi
        for name in "${ALLOWED[@]}"; do
            [[ "$text" == *"$name"* ]] || continue
            if [[ "$text" =~ (^|[^A-Za-z0-9_:.-])$name($|[^A-Za-z0-9_:.-]) && ! "$text" =~ ^[[:space:]]+-\ job:\ $name$ ]]; then
                violation "$file: $block reuses the ${KIND[$name]} job $name; only '- job: $name' in needs may name it: $bare"
            fi
        done
    done <<<"$all"

    local job definitions
    for job in "${ALLOWED[@]}"; do
        definitions="$(awk -F'\t' -v j="$job" '$2 == j && $3 !~ /^[[:space:]]/' <<<"$all")"
        if [[ -z "$definitions" ]]; then
            violation "$job is not defined"
            continue
        fi
        if [[ "$(wc -l <<<"$definitions")" -ne 1 ]]; then
            violation "$job is defined more than once: $(cut -f1 <<<"$definitions" | tr '\n' ' ')"
        fi
        check_allowed "$job" "$(awk -F'\t' -v j="$job" '$2 == j' <<<"$all" | cut -f3-)" "$all"
    done

    [[ "$FAILED" == 0 ]] || die "the environments production and github are not confined to their jobs"
    log_ok "environment production only in ${PRODUCTION_JOBS[*]}, pushes to main and its schedule only, never manual"
    log_ok "environment github only in ${GITHUB_JOBS[*]}, pushes to main and its schedule only, never manual"
}

# The environment name of a job that may use neither protected environment.
check_name() { # file block name
    if [[ "$3" == *'$'* ]]; then
        violation "$1: $2 declares environment '$3', a name with a variable; environment names must be literals"
    elif [[ ! "$3" =~ ^[a-z][a-z0-9_-]*$ ]]; then
        violation "$1: $2 declares environment '$3'; only literal names are allowed"
    elif [[ "$3" == github ]]; then
        violation "$1: $2 declares environment github, which only ${GITHUB_JOBS[*]} may use"
    fi
}

check_allowed() { # job block-lines all-lines
    local job="$1" body="$2" all="$3" header rules template settings setting environment want
    header="$(head -n 1 <<<"$body")"
    [[ "$header" == "$job:" ]] || violation "$job: the job line must be exactly '$job:' (no anchor or inline value)"
    if grep -Eq '(<<:|&[A-Za-z]|\*[A-Za-z]|!reference)' <<<"$body"; then
        violation "$job uses an anchor, merge key or !reference"
    fi
    if grep -Eq '^[[:space:]]+(when|only|except|trigger):' <<<"$body"; then
        violation "$job sets when, only, except or trigger"
    fi
    environment="$(awk '/^  environment:/ { on = 1; print; next } on && /^  [^ ]/ { on = 0 } on' <<<"$body" | sed 's/[[:space:]]*$//')"
    want="$(job_environment "$job")"
    if [[ "$environment" != "$want" ]]; then
        violation "$job must declare '$(tr -s ' \n' ' ' <<<"$want" | sed 's/^ //;s/ $//')' and nothing else as its environment"
    fi
    rules="$(awk '/^  rules:/ { on = 1; next } on && /^  [^ ]/ { on = 0 } on' <<<"$body" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    if [[ "$rules" != "$MAIN_RULE" ]]; then
        violation "$job: rules must be exactly '$MAIN_RULE'"
    fi
    for setting in "${SETTINGS[@]}"; do
        if [[ "$(grep -cxF -- "$setting" <<<"$body")" -ne 1 || "$(grep -c "^ *$(sed 's/^ *\([^:]*\):.*/\1/' <<<"$setting"):" <<<"$body")" -ne 1 ]]; then
            violation "$job must have the line '${setting#"${setting%%[![:space:]]*}"}' and no other setting of that name"
        fi
    done
    for template in $(sed -n 's/^  extends:[[:space:]]*\[\(.*\)\][[:space:]]*$/\1/p; s/^  extends:[[:space:]]*\([^[[:space:]]\{1,\}\)[[:space:]]*$/\1/p' <<<"$body" | tr ',' ' '); do
        settings="$(awk -F'\t' -v t="$template" '$2 == t' <<<"$all" | cut -f3-)"
        if [[ -z "$settings" ]]; then
            violation "$job extends $template, which is not defined in these files"
        elif grep -Eq '^  (rules|when|only|except|environment|extends|script|before_script|after_script|hooks):' <<<"$settings"; then
            violation "$job extends $template, which sets rules, when, only, except, environment, scripts or extends"
        fi
    done
    if grep -Eq '^  extends:[[:space:]]*$' <<<"$body"; then
        violation "$job: write extends as one inline list"
    fi
}

main "$@"
