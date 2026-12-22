#!/bin/bash
# Builds one ZIP per system from a commit: tools/build-release.sh [commit] [output folder]
set -euo pipefail
cd "$(dirname "$0")/.."
REF="${1:-HEAD}"; mkdir -p "${2:-dist}"; OUT="$(cd "${2:-dist}" && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
S=skills/claude-multiconta
for os in mac windows-beta; do
  D="$W/$os/claude-multiconta"; mkdir -p "$D"
  git archive "$REF" | tar -x -C "$D"
  rm -rf "$D/tests" "$D/tools" "$D/.github" "$D/.gitignore" "$D/.gitattributes"
  if [ $os = mac ]; then rm -rf "$D/$S/scripts/windows" "$D/$S/references/windows.md"
  else rm -f "$D/$S/scripts/"*.*; fi
  rm -f "$OUT/claude-multiconta-$os.zip"
  (cd "$W/$os" && zip -qrX "$OUT/claude-multiconta-$os.zip" claude-multiconta)
  echo "$OUT/claude-multiconta-$os.zip"
done
