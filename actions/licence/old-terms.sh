#!/usr/bin/env bash
# Fails when BASE..HEAD would bring code under ONLYOFFICE's new additional terms into a branch that is
# still plain AGPL-3.0 (stable-9.3 and older). Caught are upstream commits from after the licence change
# (picked, also when named in a nested cherry-pick line or picked without -x, or merged), cherry-pick
# lines naming unknown commits, new-terms headers and licence text, our "Modified by" block, a changed
# root LICENSE or MODIFICATIONS.txt, and submodule pins whose LICENSE has the new terms. Our own fixes
# and upstream commits from before the licence change pass.
# ponytail: upstream code retyped by someone else passes; a patch-id match against upstream after the
# licence change would catch partial picks.
# Usage: old-terms.sh REPO BASE HEAD
#
# SPDX-FileCopyrightText: 2026 Euro-Office contributors
# SPDX-License-Identifier: MIT

set -euo pipefail

repo=$1 base=$2 head=$3
g() { git -C "$repo" "$@"; }
status=0
error() { echo "::error$1::$2"; status=1; }
# The earliest upstream licence change (DocumentServer a07795c4b); the component repos followed by 2026-05-14
SINCE=$(date -d 2026-05-06 +%s 2>/dev/null || date -j -f %F 2026-05-06 +%s)
NEW_TERMS='Pursuant to Section 7 of the License'
new_terms() { g grep -q -F "$NEW_TERMS" "$1" -- ':(glob)LICENSE*'; }

upstream=$(g rev-list --glob='refs/tags/upstream/*')
picked=$(g log --format=%B "$base..$head" | sed -n 's/^(cherry picked from commit \([0-9a-f]\{7,40\}\))$/\1/p' | sort -u)
for sha in $(g rev-list "$base..$head") $picked; do
  # Picks from since-deleted PR branches: GitHub still serves them by sha
  g rev-parse --verify --quiet "$sha^{commit}" >/dev/null || g fetch -q --no-tags origin "$sha" 2>/dev/null || true
  if ! full=$(g rev-parse --verify --quiet "$sha^{commit}"); then
    error "" "Commit $sha is named in a cherry-pick line but can't be fetched, so its licence can't be checked."
  elif grep -qxF "$full" <<<"$upstream" && { new_terms "$full" || (($(g log -1 --format=%ct "$full") >= SINCE)); }; then
    error "" "Commit $full is upstream code from after the licence change and carries the new terms, which this branch does not use. Land it on main only."
  elif read -r at ae < <(g log -1 --format='%at %ae' "$full") && [[ $ae =~ @(onlyoffice\.com|ascensio) ]] && ((at >= SINCE)); then
    error "" "Commit $full is by $ae from after the licence change, so it is upstream code under the new terms. Land it on main only."
  fi
done

while IFS= read -r file; do
  error " file=$file" "$file is a licence file: this branch keeps plain AGPL-3.0."
done < <(g diff --no-renames --name-only "$base" "$head" -- LICENSE LICENSE.txt LICENSE.md MODIFICATIONS.txt)

# Text only main's licence, upstream's new headers and our stamp have; none of it is on stable-9.3
markers="additional terms provided in the LICENSE file|No trademark rights are granted under this License|This license applies only to such non-code elements|You can contact Ascensio System SIA by email at|$NEW_TERMS|as supplemented by the terms set forth below|Modification Notice Requirement|onlyoffice\\.com/trademark-policy|Modified by Euro-Office contributors|see MODIFICATIONS\\.txt"
while IFS=: read -r file line; do
  error " file=$file,line=$line" "New licence terms text: this branch keeps plain AGPL-3.0, keep the file's old header."
done < <(g diff --no-renames -U0 "$base" "$head" | LC_ALL=C awk -v re="$markers" '
  /^\+\+\+ / { file = substr($0, 7) }
  /^@@/ { split($3, a, ","); line = substr(a[1], 2) - 1 }
  /^\+/ && !/^\+\+\+ / { line++; if ($0 ~ re) print file ":" line }')

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
# Submodule pins: the pinned commit's LICENSE must not have the new terms (public GitHub submodules only)
while read -r _ mode _ sha _ path; do
  [[ $mode == 160000 ]] || continue
  url=$(g config -f <(g show "$head:.gitmodules") --get "submodule.$path.url" || true)
  slug=$(sed -nE 's#^(https://github\.com/|git@github\.com:)([^/]+/[^/]+)$#\2#p' <<<"${url%.git}")
  [[ -n $slug ]] || { error " file=$path" "Submodule $path: unknown URL $url, can't check the licence of $sha."; continue; }
  # A missing LICENSE (core-fonts, dictionaries) has no ONLYOFFICE terms; any other failure can't be checked
  for f in LICENSE LICENSE.txt LICENSE.md; do
    code=$(curl -sSL --retry 3 -o "$tmp" -w '%{http_code}' "https://raw.githubusercontent.com/$slug/$sha/$f") || code=000
    case $code in
      200) ! grep -qF "$NEW_TERMS" "$tmp" ||
        error " file=$path" "Submodule $path is pinned to $sha, which carries the new licence terms. Pin a commit from its stable branch." ;;
      404) ;;
      *) error " file=$path" "Submodule $path: HTTP $code for $f at $sha in $slug, can't check its licence." ;;
    esac
  done
done < <(g diff --no-renames --raw --no-abbrev "$base" "$head" | sed 's/^://')

if ((status)); then
  {
    echo "### Licence terms"
    echo "This branch predates ONLYOFFICE's new additional terms and stays plain AGPL-3.0. Only our own fixes and upstream code from before the licence change can be backported, without the new headers. See the annotations."
  } >>"${GITHUB_STEP_SUMMARY:-/dev/null}"
fi
exit "$status"
