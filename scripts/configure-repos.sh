#!/usr/bin/env bash
# Applies the org-wide repo settings: auto-merge on, PR branch updates allowed, head branches deleted on merge,
# Discussions off, and a "main" ruleset on the default branch that blocks force pushes and deletions, requires
# 1 approval and requires the CI checks listed below. The PR bypass teams below may bypass it when merging a PR,
# nextcloud-developers and org and repo admins always. Classic branch protection on the default branch is removed, rulesets replace it.
# A "stable" ruleset applies the same to stable-X.Y release branches, with the checks those branches report, which
# the release team may also bypass so that release/release.sh can create them. Retired stable-X.Y.Z branches are left out.
# A "release-tags" ruleset lets only those teams, the release team and admins create, move or delete v* tags,
# except on the odoo repos.
# Commit comments cannot be set via API, disable them in the org settings instead.
# Usage: configure-repos.sh [--dry-run] OWNER/REPO [OWNER/REPO...]
set -euo pipefail

DRY_RUN=false
[ "${1:-}" = "--dry-run" ] && { DRY_RUN=true; shift; }
[ $# -gt 0 ] || { echo "Usage: $0 [--dry-run] OWNER/REPO [OWNER/REPO...]" >&2; exit 1; }

RULESET_NAME="main"
STABLE_RULESET_NAME="stable"
TAG_RULESET_NAME="release-tags"

# Checks are pinned to the app that reports them, so nobody can fake them via the statuses API
DCO_APP_ID=1861
ACTIONS_APP_ID=15368

# gh api orgs/Euro-Office/teams/SLUG --jq .id
ALWAYS_BYPASS_TEAM_IDS="[18051093]" # nextcloud-developers, may also push to main directly
PR_BYPASS_TEAM_IDS="[17868694]" # ionos-developers, may merge PRs without approval or passing checks
RELEASE_TEAM_ID=20148551 # release, holds eo-robot which tags via release/.github/workflows/tag.yml

# Required on every repo, one "APP_ID check name" per line.
# The TEMPLATE_CHECKS come from workflow-templates/ and are only required where the synced workflow
# .github/workflows/NAME.yml has a NAME job, so repos opt in by getting the workflow synced.
GENERAL_CHECKS="$DCO_APP_ID DCO
$ACTIONS_APP_ID conventional-commits
$ACTIONS_APP_ID require-tests"
TEMPLATE_CHECKS="conventional-commits require-tests"

# Required per repo, reported by GitHub Actions, one check name per line. Names must match exactly, including the
# "..." GitHub appends when truncating long matrix job names. Never list jobs from workflows
# with pull_request paths filters: they never report on unrelated PRs and block merging.
repo_checks() {
  case "$1" in
    Euro-Office/core) echo "build (android, arm64-v8a)
build (android, x86_64)
build (macos, arm64)
build (server, rocky8, amd64)
build (server, rocky8, arm64)
build (windows, arm64)
build (windows, x64)
build-wasm
build-wasm-summary" ;;
    Euro-Office/DesktopEditors) echo "ci-result" ;;
    # Lint, licences and artifact workflows are path-filtered per example, so they can't be required
    Euro-Office/document-server-integration) echo "e2e" ;;
    Euro-Office/documentation) echo "build" ;;
    Euro-Office/DocumentServer) echo "ci-result" ;;
    Euro-Office/eurooffice-nextcloud) echo "Lint
Packaging filter
artifact
php-cs
php-lint (8.1)
php-lint (8.2)
php-lint (8.3)
php-lint (8.4)" ;;
    Euro-Office/release) echo "check" ;;
    Euro-Office/sdkjs) echo "build-test
code-style
unit-tests" ;;
    Euro-Office/server) echo "e2e" ;;
    Euro-Office/web-apps) echo "e2e
unit-tests" ;;
  esac
}

# Required on stable-* instead of repo_checks where the stable branches' CI differs from main's. Names are the ones
# stable-9.3 reports; revisit when a stable branch is cut from a main with different jobs. The rocky9 server builds are
# left out until their E2E step passes on stable-9.3.
stable_repo_checks() {
  case "$1" in
    Euro-Office/core) echo "build
build (android, arm64-v8a)
build (android, x86_64)
build-wasm
build-wasm-summary" ;;
    *) repo_checks "$1" ;;
  esac
}

# Usage: has_job REPO NAME [REF]: .github/workflows/NAME.yml has a NAME job
has_job() {
  gh api -H "Accept: application/vnd.github.raw" "repos/$1/contents/.github/workflows/$2.yml${3:+?ref=$3}" 2>/dev/null |
    grep -q "^  $2:\$"
}

# Usage: checks_json GENERAL_CHECKS REPO_CHECKS
checks_json() {
  {
    jq -R 'select(. != "") | capture("^(?<integration_id>[0-9]+) (?<context>.+)$") | .integration_id |= tonumber' <<<"$1"
    jq -R --argjson app "$ACTIONS_APP_ID" 'select(. != "") | {context: ., integration_id: $app}' <<<"$2"
  } | jq -s .
}

# Usage: ruleset NAME INCLUDE_REF EXCLUDE_REFS_JSON CHECKS EXTRA_ALWAYS_BYPASS_TEAM_IDS DISMISS_STALE_REVIEWS
ruleset() {
  jq -n --arg name "$1" --arg ref "$2" --argjson exclude "$3" --argjson checks "$4" \
      --argjson always "$(jq -n "$ALWAYS_BYPASS_TEAM_IDS + $5")" --argjson pr "$PR_BYPASS_TEAM_IDS" \
      --argjson dismiss_stale_reviews "$6" '{
    name: $name,
    target: "branch",
    enforcement: "active",
    bypass_actors: ([$always[] | { actor_id: ., actor_type: "Team", bypass_mode: "always" }]
      + [$pr[] | { actor_id: ., actor_type: "Team", bypass_mode: "pull_request" }] + [
      { actor_id: 1, actor_type: "OrganizationAdmin", bypass_mode: "always" },
      { actor_id: 5, actor_type: "RepositoryRole", bypass_mode: "always" }
    ]),
    conditions: { ref_name: { include: [$ref], exclude: $exclude } },
    rules: ([
      { type: "non_fast_forward" },
      { type: "deletion" },
      { type: "pull_request", parameters: {
          required_approving_review_count: 1,
          dismiss_stale_reviews_on_push: $dismiss_stale_reviews,
          require_code_owner_review: false,
          require_last_push_approval: false,
          required_review_thread_resolution: false
      } }
    ] + if $checks == [] then [] else [
      { type: "required_status_checks", parameters: {
          strict_required_status_checks_policy: false,
          required_status_checks: $checks
      } }
    ] end)
  }'
}

tag_ruleset() {
  jq -n --arg name "$TAG_RULESET_NAME" --argjson teams "$(jq -n "$ALWAYS_BYPASS_TEAM_IDS + $PR_BYPASS_TEAM_IDS")" \
      --argjson release "$RELEASE_TEAM_ID" '{
    name: $name,
    target: "tag",
    enforcement: "active",
    bypass_actors: ([$teams[], $release | { actor_id: ., actor_type: "Team", bypass_mode: "always" }] + [
      { actor_id: 1, actor_type: "OrganizationAdmin", bypass_mode: "always" },
      { actor_id: 5, actor_type: "RepositoryRole", bypass_mode: "always" }
    ]),
    conditions: { ref_name: { include: ["refs/tags/v*"], exclude: [] } },
    rules: [{ type: "creation" }, { type: "update" }, { type: "deletion" }]
  }'
}

# Usage: upsert_ruleset REPO NAME < ruleset.json
upsert_ruleset() {
  local id
  id=$(gh api "repos/$1/rulesets" --jq ".[] | select(.name == \"$2\") | .id")
  if [ -n "$id" ]; then
    gh api -X PUT "repos/$1/rulesets/$id" --input - >/dev/null
  else
    gh api -X POST "repos/$1/rulesets" --input - >/dev/null
  fi
}

for repo in "$@"; do
  echo "==> $repo"
  general=$GENERAL_CHECKS
  for check in $TEMPLATE_CHECKS; do
    if ! has_job "$repo" "$check"; then
      echo "    warning: .github/workflows/$check.yml missing or outdated, not requiring $check" >&2
      general=$(grep -v " $check\$" <<<"$general")
    fi
  done
  # Backports carry no new code to test, and the stable branches may predate require-tests
  stable_general=$(grep -v " require-tests\$" <<<"$general")
  stable_branches=$(gh api "repos/$repo/branches?per_page=100" --paginate \
    --jq '.[].name | select(test("^stable-[0-9]+\\.[0-9]+$"))')
  for branch in $stable_branches; do
    if grep -q " conventional-commits\$" <<<"$stable_general" && ! has_job "$repo" conventional-commits "$branch"; then
      echo "    warning: $branch has no conventional-commits workflow, not requiring it on stable-X.Y" >&2
      stable_general=$(grep -v " conventional-commits\$" <<<"$stable_general")
    fi
  done
  checks=$(checks_json "$general" "$(repo_checks "$repo")")
  stable_checks=$(checks_json "$stable_general" "$(stable_repo_checks "$repo")")
  jq -r '"    required checks:", (.[] | "      - \(.context)")' <<<"$checks"
  jq -r '"    required checks on stable-X.Y:", (.[] | "      - \(.context)")' <<<"$stable_checks"
  $DRY_RUN && continue

  gh repo edit "$repo" --enable-auto-merge --allow-update-branch --delete-branch-on-merge --enable-discussions=false

  # Weblate enables auto-merge after review. GitHub must invalidate that review when the diff changes.
  dismiss_stale_reviews=false
  [[ "$repo" == Euro-Office/web-apps ]] && dismiss_stale_reviews=true
  ruleset "$RULESET_NAME" "~DEFAULT_BRANCH" "[]" "$checks" "[]" "$dismiss_stale_reviews" |
    upsert_ruleset "$repo" "$RULESET_NAME"
  ruleset "$STABLE_RULESET_NAME" "refs/heads/stable-*" '["refs/heads/stable-*.*.*"]' "$stable_checks" "[$RELEASE_TEAM_ID]" false |
    upsert_ruleset "$repo" "$STABLE_RULESET_NAME"
  branch=$(gh api "repos/$repo" --jq .default_branch)
  if gh api "repos/$repo/branches/$branch/protection" >/dev/null 2>&1; then
    echo "    removing classic branch protection on $branch"
    gh api -X DELETE "repos/$repo/branches/$branch/protection" >/dev/null
  fi
  [[ "$repo" == *odoo* ]] || tag_ruleset | upsert_ruleset "$repo" "$TAG_RULESET_NAME"
done
