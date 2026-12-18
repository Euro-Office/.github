#!/usr/bin/env bash
# Checks actions/licence/record.sh with a stub modrecord. Usage: ./test-record.sh
set -euo pipefail

RECORD="$(cd "$(dirname "$0")/.." && pwd)/actions/licence/record.sh"
fail() { echo "FAIL: $1" >&2; exit 1; }
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
mkdir -p "$dir/tool/configs" "$dir/tool/modrecord" "$dir/ws"
touch "$dir/tool/configs/repo.conf"
# The stub writes a record, or fails like a commit modrecord can't classify (STUB_FAIL=1).
cat >"$dir/tool/modrecord/__main__.py" <<'PY'
import os, sys
if os.environ.get("STUB_FAIL"):
    sys.exit("modrecord: abc is authored from onlyoffice.com but not listed")
open(sys.argv[sys.argv.index("-o") + 1], "w").write("Modifications to repo\n")
PY
git -C "$dir/ws" init -q
git -C "$dir/ws" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
sha=$(git -C "$dir/ws" rev-parse HEAD)

# Usage: expect EXIT PATTERN NAME [ENV...]: runs record.sh for "." and checks its exit and output
expect() {
  local want=$1 pattern=$2 name=$3 out code=0
  shift 3
  out=$(cd "$dir/tool" && env "$@" bash "$RECORD" "$dir/ws" repo . 2>&1) || code=$?
  [[ $code == "$want" ]] || fail "$name: expected exit $want, got $code: $out"
  grep -q -- "$pattern" <<<"$out" || fail "$name: no '$pattern' in: $out"
}

expect 0 "repo: record written for $sha" "record written" REF_TYPE=branch
expect 1 "^::warning::repo: no modification record for $sha" "failed record off tags warns" REF_TYPE=branch STUB_FAIL=1
expect 1 "^::error::repo: no modification record for $sha" "failed record on a tag errors" REF_TYPE=tag STUB_FAIL=1
echo "PASS"
