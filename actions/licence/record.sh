#!/usr/bin/env bash
# Writes the full MODIFICATIONS.txt of each submodule (. is the repository itself) for its checked-out
# commit. Runs from a licence-modification-tooling checkout. A failed record names the commit in an
# annotation: an error on tags, a warning elsewhere, where callers let the build ship the committed
# note instead (continue-on-error).
# Usage: REF_TYPE=<tag|branch> record.sh WORKSPACE REPO SUBMODULE...
#
# SPDX-FileCopyrightText: 2026 Euro-Office contributors
# SPDX-License-Identifier: MIT

set -euo pipefail
ws=$1 repo=$2
shift 2
(( $# )) || { echo "::error::Set submodules for the record mode."; exit 2; }
for s in "$@"; do
  if [[ "$s" == . ]]; then
    name=$repo dir=$ws
  else
    name=$s dir=$ws/$s
    # A full clone: the record reads the whole history and the upstream/* tags.
    git -C "$ws" submodule update --init -- "$s"
  fi
  [[ "$(git -C "$dir" rev-parse --is-shallow-repository)" == false ]] ||
    { echo "::error::$s is a shallow clone: check out with fetch-depth: 0 and without submodules."; exit 2; }
  [[ -f "configs/$name.conf" ]] || { echo "::error::No record config configs/$name.conf."; exit 2; }
  sha=$(git -C "$dir" rev-parse HEAD)
  if ! python3 -m modrecord --repo "$dir" --config "configs/$name.conf" --ref HEAD -o "$dir/MODIFICATIONS.txt"; then
    if [[ "${REF_TYPE:-}" == tag ]]; then
      echo "::error::$name: no modification record for $sha (see the log), a tag build needs the full record."
    else
      echo "::warning::$name: no modification record for $sha (see the log), this build ships the committed MODIFICATIONS.txt note instead of the full record."
    fi
    exit 1
  fi
  # A build must ship the full record, never the committed note.
  ! grep -q '^git history: ' "$dir/MODIFICATIONS.txt" ||
    { echo "::error::$name: MODIFICATIONS.txt is still the note, not the full record."; exit 1; }
  echo "$name: record written for $sha"
done
