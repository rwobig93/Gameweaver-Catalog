#!/usr/bin/env bash
# Negative-case tests of scripts/ci/check-environment-scope.sh: each case takes a valid pipeline
# fixture, breaks one rule the guard enforces and expects the guard to fail with that rule's message.
# The guard is what keeps the signing key and the GitHub token away from other jobs.
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/tests/check-environment-scope.sh, changed for the two
# jobs here.
#
# Usage: scripts/ci/tests/check-environment-scope.sh
# Exit: 0 every check passed; 1 one failed.
# The fixture text holds unexpanded CI variables on purpose.
# shellcheck disable=SC2016
# shellcheck source=../../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
# shellcheck source=helpers.sh
source "$GW_ROOT/scripts/ci/tests/helpers.sh"

readonly GUARD="$GW_ROOT/scripts/ci/check-environment-scope.sh"
readonly RULE='    - if: ($CI_PIPELINE_SOURCE == "push" || $CI_PIPELINE_SOURCE == "schedule") && $CI_COMMIT_BRANCH == "main"'
readonly ROOT_FILE=$'include:\n  - local: .gitlab/ci/jobs.yml\n'

secret_job() { # name environment
    printf '%s:\n  extends: [.linux]\n  stage: publish\n  image: $PIPELINE_IMAGE_DIGEST\n  interruptible: false\n  cache: []\n' "$1"
    printf '  environment:\n    name: %s\n    action: access\n  variables:\n    GIT_STRATEGY: clone\n  rules:\n%s\n  script:\n    - echo run\n\n' "$2" "$RULE"
}
base_jobs() {
    printf '.linux:\n  tags: [linux]\n\n'
    secret_job publish:stable production
    secret_job mirror:github github
    printf 'lint:\n  extends: [.linux]\n  script:\n    - echo lint\n'
}
BASE="$(base_jobs)"
with() { printf '%s\n\n%s' "$BASE" "$1"; }
job_with() { with $'build:\n  extends: [.linux]\n'"$1"$'\n  script:\n    - echo build'; } # lines of the job body
# in_job <job> <sed command>: the fixture with one job changed.
in_job() {
    local changed
    changed="$(sed "/^$1:\$/,/^\$/ $2" <<<"$BASE")"
    [[ "$changed" != "$BASE" ]] || printf 'the test changed nothing\n'
    printf '%s' "$changed"
}

guard() { # jobs-file-text [root-file-text]
    local dir="$T/fixture"
    rm -rf "${dir:?}"
    mkdir -p "$dir/scripts/ci" "$dir/scripts/lib" "$dir/.gitlab/ci"
    cp "$GUARD" "$dir/scripts/ci/"
    cp "$GW_ROOT/scripts/lib/common.sh" "$dir/scripts/lib/"
    printf '%s' "${2:-$ROOT_FILE}" >"$dir/.gitlab-ci.yml"
    printf '%s\n' "$1" >"$dir/.gitlab/ci/jobs.yml"
    bash "$dir/scripts/ci/check-environment-scope.sh"
}
accepted() { check "accepts $1" run guard "${@:2}"; }                        # name jobs [root]
refused() { check "refuses $1" fails_with "$2" guard "${@:3}"; }              # name message jobs [root]

accepted "the valid fixture" "$BASE"
accepted "a job that needs the two and has its own environment" \
    "$(job_with $'  environment:\n    name: staging\n    action: prepare\n  needs:\n    - job: publish:stable\n    - job: mirror:github')"

# Other jobs and the environments.
refused "another job in production" "mentions production" "$(job_with '  environment: production')"
refused "production in a script" "mentions production" "$(with $'build:\n  script:\n    - echo "deploy to Production"')"
refused "a template in production" "mentions production" "$(with $'.deploy:\n  environment: production')"
refused "an environment name with a variable" "declares environment" "$(job_with '  environment: $DEPLOY_ENV')"
refused "a block with a variable name" "name with a variable" "$(job_with $'  environment:\n    name: review/$CI_COMMIT_REF_SLUG')"
refused "another job in github" "declares environment github" "$(job_with '  environment: github')"
refused "github as a block" "declares environment github" "$(job_with $'  environment:\n    name: github\n    action: access')"
refused "github after the action" "declares environment github" "$(job_with $'  environment:\n    action: access\n    name: github')"
refused "github in a flow mapping" "only literal names" "$(job_with '  environment: {name: github}')"
refused "github in quotes" "only literal names" "$(job_with '  environment: "github"')"
refused "github in quotes in a block" "only literal names" "$(job_with $'  environment:\n    name: "github"')"
refused "github with a comment" "only literal names" "$(job_with '  environment: github # x')"
refused "a folded name" "only literal names" "$(job_with $'  environment:\n    name: >-\n      github')"
refused "a name on the next line" "cannot read" "$(job_with $'  environment:\n    github')"
refused "a quoted environment key" "cannot read" "$(job_with '  "environment": github')"
refused "a quoted name key" "cannot read" "$(job_with $'  environment:\n    "name": github')"
refused "a job as a flow mapping" "cannot read" "$(with 'build: {environment: github, script: [echo]}')"
refused "a template in github" "declares environment github" "$(with $'.deploy:\n  environment: github')"
refused "a job with a similar name" "declares environment github" "$(with $'mirror:github-2:\n  environment: github\n  script:\n    - echo build')"

# Other jobs and the secrets.
for name in WT_GITHUB_MIRROR_TOKEN GW_CATALOG_MINISIGN_SECRET_KEY GW_CATALOG_MINISIGN_PASSWORD; do
    refused "another job that names $name" "mentions $name" "$(job_with "  variables:"$'\n'"    X: \$$name")"
done
refused "an allowed job that prints its secret" "mentions GW_CATALOG_MINISIGN_PASSWORD" \
    "$(in_job publish:stable 's/echo run/echo "$GW_CATALOG_MINISIGN_PASSWORD"/')"

# Reuse of an allowed job.
refused "extends in a list" "reuses the .* job publish:stable" "$(with $'build:\n  extends: [publish:stable]\n  script:\n    - echo build')"
refused "extends as a word" "reuses the .* job publish:stable" "$(with $'build:\n  extends: publish:stable\n  script:\n    - echo build')"
refused "extends in a block list" "reuses the .* job mirror:github" "$(with $'build:\n  extends:\n    - mirror:github\n  script:\n    - echo build')"
refused "extends in quotes" "reuses the .* job publish:stable" "$(with $'build:\n  extends: ["publish:stable"]\n  script:\n    - echo build')"
refused "a reference" "reuses the .* job mirror:github" "$(with $'build:\n  script:\n    - !reference [mirror:github, script]')"
refused "a second definition" "publish:stable is defined more than once" "$(with "$(secret_job publish:stable production)")"
refused "a second definition of the mirror" "mirror:github is defined more than once" "$(with "$(secret_job mirror:github github)")"
refused "a pipeline without the publish job" "publish:stable is not defined" "$(sed 's/^publish:stable:$/publish:other:/; s/name: production/name: staging/' <<<"$BASE")"

# Shape of the allowed jobs.
for job in publish:stable mirror:github; do
    refused "$job in merge requests" "$job: rules must be exactly" "$(in_job "$job" 's/"schedule"/"merge_request_event"/')"
    refused "$job on another branch" "$job: rules must be exactly" "$(in_job "$job" 's/== "main"/== "develop"/')"
    refused "$job on any branch" "$job: rules must be exactly" "$(in_job "$job" 's/ && $CI_COMMIT_BRANCH.*//')"
    refused "$job with a second rule" "$job: rules must be exactly" "$(in_job "$job" 's/^  script:$/    - if: $CI_PIPELINE_SOURCE == "web"\n  script:/')"
    refused "$job without rules" "$job: rules must be exactly" "$(in_job "$job" '{ /^  rules:$/d; /CI_COMMIT_BRANCH/d }')"
    refused "$job started by hand" "sets when, only, except or trigger" "$(in_job "$job" 's/^  stage: publish$/  stage: publish\n  when: manual/')"
    refused "$job with only" "sets when, only, except or trigger" "$(in_job "$job" 's/^  stage: publish$/  stage: publish\n  only:\n    - main/')"
    refused "$job as a trigger" "sets when, only, except or trigger" "$(in_job "$job" 's/^  stage: publish$/  stage: publish\n  trigger: other\/project/')"
    refused "$job without action" "$job must declare" "$(in_job "$job" '{ /^    action: access$/d }')"
    refused "$job in another environment" "$job must declare" "$(in_job "$job" 's/^    name: .*$/    name: staging/')"
    refused "$job with two environments" "$job must declare" "$(in_job "$job" 's/^  stage: publish$/  stage: publish\n  environment: staging/')"
    refused "$job with an anchor" "uses an anchor, merge key or !reference" "$(in_job "$job" 's/^  stage: publish$/  stage: \&stage/')"
    refused "$job with a reference" "uses an anchor, merge key or !reference" "$(in_job "$job" 's/^    - echo run$/    - !reference [lint, script]/')"
    refused "$job with an unknown template" "which is not defined" "$(in_job "$job" 's/^  extends: .*$/  extends: [.other]/')"
    refused "$job with extends as a block list" "write extends as one inline list" "$(in_job "$job" 's/^  extends: .*$/  extends:\n    - .linux/')"
    refused "$job on another image" "$job must have the line 'image:" "$(in_job "$job" 's/^  image: .*$/  image: alpine/')"
    refused "$job with a cache" "$job must have the line 'cache:" "$(in_job "$job" 's/^  cache: .*$/  cache:\n    paths: [x]/')"
    refused "$job that can be interrupted" "$job must have the line 'interruptible:" "$(in_job "$job" 's/^  interruptible: .*$/  interruptible: true/')"
    refused "$job in a used checkout" "$job must have the line 'GIT_STRATEGY:" "$(in_job "$job" 's/GIT_STRATEGY: clone/GIT_STRATEGY: fetch/')"
done
refused "the mirror in production" "mentions production" "$(in_job mirror:github 's/name: github/name: production/')"
refused "the publish job in github" "publish:stable must declare" "$(in_job publish:stable 's/name: production/name: github/')"
refused "an anchor on the job line" "the job line must be exactly" "$(sed 's/^publish:stable:$/publish:stable: \&publish/' <<<"$BASE")"
for line in 'rules:\n    - when: always' 'environment: staging' 'before_script:\n    - echo x' 'script:\n    - echo x'; do
    refused "a template with ${line%%:*}" "which sets rules" "$(sed "s/^\\.linux:\$/.linux:\\n  $line/" <<<"$BASE")"
done

# What reaches every job.
refused "a global script" "applies to every job" "$(with $'before_script:\n  - echo x')"
refused "a default script" "applies to every job" "$(with $'default:\n  before_script:\n    - echo x')"
refused "a default hook" "applies to every job" "$(with $'default:\n  hooks:\n    pre_get_sources_script:\n      - echo x')"
refused "a variable that loads code" "sets BASH_ENV" "$(with $'variables:\n  BASH_ENV: x.sh')"

# The pipeline files themselves.
refused "a remote include" "include that is not local" "$BASE" $'include:\n  - local: .gitlab/ci/jobs.yml\n  - remote: https://example.invalid/jobs.yml\n'
refused "a project include" "include that is not local" "$BASE" $'include:\n  - local: .gitlab/ci/jobs.yml\n  - project: other/project\n    file: jobs.yml\n'
refused "a template include" "include that is not local" "$BASE" $'include:\n  - local: .gitlab/ci/jobs.yml\n  - template: Jobs/SAST.gitlab-ci.yml\n'
refused "an unreadable line" "unreadable top-level line" "$(with 'this line is not a job')"
refused "a missing file" "which does not exist" "$BASE" $'include:\n  - local: .gitlab/ci/missing.yml\n'

check "accepts the pipeline of this repository" run bash "$GUARD"
finish "check-environment-scope"
