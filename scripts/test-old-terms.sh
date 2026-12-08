#!/usr/bin/env bash
# Checks actions/licence/old-terms.sh against a throwaway repository. Usage: ./test-old-terms.sh
set -euo pipefail

CHECK="$(cd "$(dirname "$0")/.." && pwd)/actions/licence/old-terms.sh"
fail() { echo "FAIL: $1" >&2; exit 1; }
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
g() { git -C "$dir" -c user.name=t -c user.email=t@example.com -c protocol.file.allow=always "$@"; }
# Usage: commit FILE LINE MESSAGE [DATE]
commit() { echo "$2" >>"$dir/$1"; g add "$1"; GIT_AUTHOR_DATE=${4:-} GIT_COMMITTER_DATE=${4:-} g commit -qm "$3"; }

g init -q -b upstream
commit a.c 'old header' 'upstream 9.3' 2026-03-01T12:00:00
g tag upstream/v9.3.1
commit b.c 'fix before the licence change' 'upstream old' 2026-04-20T12:00:00
upstream_old=$(g rev-parse HEAD)
commit LICENSE 'Pursuant to Section 7 of the License' 'upstream licence' 2026-04-30T12:00:00
commit m.c 'fix after the licence change, dated before it' 'upstream mid' 2026-05-01T12:00:00
upstream_terms=$(g rev-parse HEAD)
commit n.c 'fix in 9.4' 'upstream 9.4' 2026-06-01T12:00:00
g tag upstream/v9.4.0
upstream_new=$(g rev-parse HEAD)
# DocumentServer changed its licence first: other repos have commits after that without the new LICENSE yet
g checkout -q -b side "$upstream_old"
commit w.c 'fix in the licence window' 'upstream window' 2026-05-10T12:00:00
g tag upstream/side
upstream_window=$(g rev-parse HEAD)
g checkout -q -b main upstream/v9.3.1
commit c.c 'own fix' 'fix: own'
own_fix=$(g rev-parse HEAD)
g checkout -q -b stable-9.3 upstream/v9.3.1

# Usage: expect pass|fail NAME: runs the check on the commits on top of stable-9.3, then drops them
expect() {
  local out=0
  "$CHECK" "$dir" stable-9.3 HEAD >/dev/null || out=$?
  [[ $1 == pass && $out == 0 || $1 == fail && $out == 1 ]] || fail "$2: expected $1, exit $out"
  g checkout -q -B scratch stable-9.3 2>/dev/null
}
g checkout -q -b scratch

expect pass "no change"
g cherry-pick -x "$own_fix" >/dev/null; expect pass "own fix picked with -x (backportbot)"
g cherry-pick -x "$upstream_old" >/dev/null; expect pass "upstream pick from before the licence change"
commit d.c 'Modified by Euro-Office contributors' 'fix: stamp'; expect fail "our modified block"
commit d.c 'see MODIFICATIONS.txt' 'fix: stamp'; expect fail "our record pointer"
commit d.c ' * additional terms provided in the LICENSE file.' 'fix: header'; expect fail "new upstream header"
commit LICENSE.txt 'plain' 'chore: licence'; expect fail "licence file"
g cherry-pick -x "$upstream_new" >/dev/null; expect fail "upstream pick after the licence change"
g cherry-pick -x "$upstream_terms" >/dev/null; expect fail "upstream pick with the new terms in its tree"
g cherry-pick -x "$upstream_window" >/dev/null; expect fail "upstream pick dated after the first licence change"
g cherry-pick "$upstream_new" >/dev/null
g commit -q --amend -m "fix: pick"$'\n\n'"(cherry picked from commit $own_fix)"$'\n'"(cherry picked from commit $upstream_new)"
expect fail "upstream pick named in a nested trailer"
g merge -q --no-edit --no-ff upstream/v9.4.0; expect fail "merge of upstream history"
echo x >"$dir/f.c"; g add f.c
GIT_AUTHOR_DATE=2026-06-01T12:00:00 g -c user.email=dev@onlyoffice.com commit -qm 'fix: picked without -x'
expect fail "upstream author after the licence change"
echo x >"$dir/f.c"; g add f.c
GIT_AUTHOR_DATE=2026-04-01T12:00:00 g -c user.email=dev@onlyoffice.com commit -qm 'fix: picked without -x'
expect pass "upstream author before the licence change"
commit e.c x $'fix: x\n\n(cherry picked from commit 0123456789abcdef0123456789abcdef01234567)'; expect fail "pick from an unknown commit"
g submodule add -q "$dir" sub 2>/dev/null; g commit -qm 'chore: submodule'; expect fail "submodule pin that can't be checked"

echo "old-terms: all checks passed"
