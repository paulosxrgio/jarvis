#!/usr/bin/env bash
# Writes fork/PATCHES.md: every file of Coucou that Jarvis changes, with its size of change
# and its FORK markers. Run it after each change to an upstream file (and in each sync).
#   ./fork/list-patches.sh [upstream ref]   (default: upstream/main)
set -euo pipefail
cd "$(dirname "$0")/.."
REF="${1:-upstream/main}"
BASE="$(git merge-base HEAD "$REF")"
OUT=fork/PATCHES.md
{
  echo "# Arquivos do Coucou alterados pelo Jarvis"
  echo
  echo "Gerado por \`fork/list-patches.sh\` contra \`$REF\` (base \`${BASE:0:10}\`). Não edite à mão."
  echo "Todo o código novo do Jarvis fica fora desta lista (NotchBuddy/Sources/Jarvis, NotchBuddy/JarvisResources, fork/, scripts/jarvis/, tests/Jarvis*)."
  echo
  echo "| Arquivo | Linhas (+/−) | Marcadores FORK |"
  echo "|---|---|---|"
  git diff --numstat "$BASE" HEAD -- . ':!referencias' ':!fork' ':!scripts/jarvis' ':!NotchBuddy/Sources/Jarvis' \
      ':!NotchBuddy/JarvisResources' ':!docs' ':!tests/Jarvis*' ':!scripts/test-jarvis*' \
      ':!README.md' ':!CLAUDE.md' ':!AGENTS.md' ':!ROADMAP.md' ':!CHANGELOG.md' ':!DESIGN_SYSTEM.md' ':!.gitignore' ':!.gitmodules' \
    | while read -r add del file; do
        [ -f "$file" ] || continue
        marks=$(grep -c "FORK" "$file" 2>/dev/null || true)
        echo "| \`$file\` | +$add / −$del | $marks |"
      done
} > "$OUT"
echo "$OUT: $(grep -c '^| `' "$OUT") arquivos"
