#!/usr/bin/env bash
# Describes the settings of the GitLab project that the pipeline files cannot hold, and compares the
# project with them. Run by a person who is a Maintainer; after Gameweaver's script of the same name.
#
# Usage: scripts/setup-gitlab-project.sh [--apply]
#   (default)  read only: prints what matches and what differs
#   --apply    changes what differs; a second run then reports no changes. Never touches CI/CD
#              variables: their values belong to the owner
#
# Sections:
#   project     fast-forward merges without squash, a pipeline that must pass, resolved discussions, no
#               pipelines for forks, job logs for members only, job tokens may push (publish:stable)
#   branches    main: merge requests only. stable: pushes by Maintainers only, which includes the job
#               token of a pipeline a Maintainer started. No force push on either
#   variables   the three secrets exist, protected, masked, hidden, unexpanded and limited to their
#               environment. Checked only
#   schedule    one active weekly pipeline on main, which signs the catalog again
#
# Env: PROJECT_PATH   default applications/gameweaver-catalog
#      GITLAB_HOST    default gitlab.wobig.tech
# Needs glab, signed in, and jq. The script never sees the token.
# Exit: 0 everything matches or was applied; 1 something differs, or a request failed.
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

APPLY=0
case "${1:-}" in
    --apply) APPLY=1 ;;
    "") ;;
    *) die "usage: scripts/setup-gitlab-project.sh [--apply]" ;;
esac
require_cmd glab
require_cmd jq
export GITLAB_HOST="${GITLAB_HOST:-gitlab.wobig.tech}"
PROJECT_PATH="${PROJECT_PATH:-applications/gameweaver-catalog}"
readonly PROJECT="projects/${PROJECT_PATH//\//%2F}"
readonly CRON="17 4 * * 1"

DIFFERENT=0
different() {
    log_warn "$*"
    DIFFERENT=$((DIFFERENT + 1))
}

get() { glab api "$PROJECT$1" || die "could not read $PROJECT$1"; }

# change <method> <sub-path> <json> <what>: with --apply sends the change, else reports it.
change() {
    if ((APPLY)); then
        printf '%s' "$3" | glab api -X "$1" "$PROJECT$2" -H "Content-Type: application/json" --input - >/dev/null || die "could not change $4"
        log_ok "changed: $4"
    else
        different "$4"
    fi
}

section_project() {
    local want have changes
    want='{
        "merge_method": "ff", "squash_option": "never",
        "only_allow_merge_if_pipeline_succeeds": true,
        "only_allow_merge_if_all_discussions_are_resolved": true,
        "remove_source_branch_after_merge": true,
        "ci_allow_fork_pipelines_to_run_in_parent_project": false,
        "public_jobs": false,
        "ci_push_repository_for_job_token_allowed": true,
        "ci_pipeline_variables_minimum_override_role": "maintainer"
    }'
    have="$(get "")"
    changes="$(jq -c --argjson want "$want" '. as $have | $want | with_entries(select(.value != $have[.key]))' <<<"$have")"
    if [[ "$changes" == "{}" ]]; then log_ok "project settings match"; else change PUT "" "$changes" "project settings: $changes"; fi
}

section_branches() { # access levels: 0 no one, 30 Developers and up, 40 Maintainers
    local have name push merge now want
    have="$(get "/protected_branches?per_page=100")"
    while read -r name push merge; do
        want="$(jq -nc --argjson p "$push" --argjson m "$merge" '{push: [$p], merge: [$m], force: false}')"
        now="$(jq -c --arg n "$name" '.[] | select(.name == $n) |
            {push: [.push_access_levels[].access_level], merge: [.merge_access_levels[].access_level], force: .allow_force_push}' <<<"$have")"
        if [[ "$now" == "$want" ]]; then
            log_ok "branch $name is protected: $now"
        elif [[ -z "$now" ]]; then
            change POST /protected_branches "$(jq -nc --arg n "$name" --argjson p "$push" --argjson m "$merge" \
                '{name: $n, push_access_level: $p, merge_access_level: $m, allow_force_push: false}')" "branch $name is not protected"
        else
            # Changing a rule means deleting it first, which would leave the branch open for a moment.
            different "branch $name has $now instead of $want: change it under Settings > Repository > Protected branches"
        fi
    done <<<$'main 0 30\nstable 40 0'
}

section_variables() {
    local have key scope now
    # Only these fields leave jq: a value must not reach the terminal.
    have="$(get "/variables?per_page=100" | jq -c '[.[] | {key, protected, masked, hidden, raw, environment_scope}]')"
    while read -r key scope; do
        now="$(jq -c --arg k "$key" '.[] | select(.key == $k) | del(.key)' <<<"$have")"
        if [[ "$now" == "$(jq -nc --arg s "$scope" '{protected: true, masked: true, hidden: true, raw: true, environment_scope: $s}')" ]]; then
            log_ok "variable $key exists for the environment $scope only"
        else
            different "variable $key is ${now:-missing}; the owner sets it (docs/pipeline.md#credentials)"
        fi
    done <<<$'GW_CATALOG_MINISIGN_SECRET_KEY production\nGW_CATALOG_MINISIGN_PASSWORD production\nWT_GITHUB_MIRROR_TOKEN github'
}

section_schedule() {
    local count
    count="$(get "/pipeline_schedules?per_page=100" | jq '[.[] | select(.active and (.ref == "main" or .ref == "refs/heads/main"))] | length')"
    case "$count" in
        1) log_ok "one active schedule on main" ;;
        0) change POST /pipeline_schedules "$(jq -nc --arg c "$CRON" \
            '{description: "Weekly: sign the catalog again", ref: "refs/heads/main", cron: $c, cron_timezone: "UTC", active: true}')" \
            "there is no active schedule on main" ;;
        *) different "$count active schedules on main; one is enough" ;;
    esac
}

section_project
section_branches
section_variables
section_schedule
((DIFFERENT == 0)) || die "$DIFFERENT difference(s)"
log_ok "$PROJECT_PATH is set up"
