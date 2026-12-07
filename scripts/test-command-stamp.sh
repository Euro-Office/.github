#!/usr/bin/env bash
# Checks the Commit step of workflow-templates/command-stamp.yml (needs yq). Usage: ./test-command-stamp.sh
set -euo pipefail

TEMPLATE="$(cd "$(dirname "$0")/.." && pwd)/workflow-templates/command-stamp.yml"
STEP=$(yq -r '.jobs.stamp.steps[] | select(.name == "Commit") | .run' "$TEMPLATE")
fail() { echo "FAIL: $1" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# A repository with one commit, then what the licence action leaves behind: a changed file
# and the untracked tooling checkout
setup() {
  rm -rf "$tmp/repo" && git init -q "$tmp/repo" && cd "$tmp/repo"
  echo 'a {}' > index.css && echo note > MODIFICATIONS.txt
  git add . && git -c user.name=dev -c user.email=dev@example.com commit -qm "fix: change"
  printf '/* notice */\na {}\n' > index.css
  mkdir .licence-tooling && touch .licence-tooling/tool.py
}
commit() { : > "$tmp/out"; GITHUB_OUTPUT="$tmp/out" OPTION="$1" bash -c "$STEP" > /dev/null; }
out() { sed -n "s/^$1=//p" "$tmp/out"; }

setup; base=$(git rev-parse HEAD); commit commit
[[ "$(out stamped)" == 1 ]] || fail "commit: stamped count"
[[ "$(out head)" == "$base" ]] || fail "commit: head before the commit"
[[ "$(git log -1 --format=%s)" == "chore(licence): add the licence notices" ]] || fail "commit: message"
[[ "$(git log -1 --format=%an)" == eo-robot ]] || fail "commit: author"
git log -1 --format=%B | grep -qx 'Signed-off-by: eo-robot <237972089+eo-robot@users.noreply.github.com>' || fail "commit: sign-off"
[[ ! -e .licence-tooling ]] || fail "commit: tooling checkout left behind"
[[ -z "$(git show --name-only --format= HEAD | grep -v '^index.css$')" ]] || fail "commit: committed more than the notice"

commit commit
[[ "$(out stamped)" == 0 ]] || fail "nothing to stamp: still committed"

setup; commit fixup
[[ "$(git log -1 --format=%s)" == "fixup! fix: change" ]] || fail "fixup: message"

setup; commit amend
[[ "$(git rev-list --count HEAD)" == 1 ]] || fail "amend: added a commit"
[[ "$(git log -1 --format=%an)" == dev ]] || fail "amend: changed the author"
git log -1 --format=%B | grep -qx 'Signed-off-by: eo-robot <237972089+eo-robot@users.noreply.github.com>' || fail "amend: sign-off"

echo "OK"
