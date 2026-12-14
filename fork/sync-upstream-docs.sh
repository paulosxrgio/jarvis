#!/usr/bin/env bash
# Copies Coucou's README.md, CLAUDE.md and CHANGELOG.md from the upstream ref into docs/upstream/,
# and makes sure the "ours" merge driver is set (Jarvis keeps its own root files).
#   ./fork/sync-upstream-docs.sh [upstream ref]   (default: upstream/main)
set -euo pipefail
cd "$(dirname "$0")/.."
REF="${1:-upstream/main}"
git config merge.ours.driver true
for f in README.md CLAUDE.md CHANGELOG.md; do
  git show "$REF:$f" > "docs/upstream/$f"
done
echo "docs/upstream atualizado a partir de $REF"
