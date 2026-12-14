#!/usr/bin/env bash
# Remove o Jarvis. Com --hooks, também tira os hooks do Jarvis do Claude Code e do Codex
# (backup datado antes, mostra o que muda e pede confirmação). Os hooks do Coucou ficam.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BUNDLE_ID="io.github.paulosxrgio.Jarvis"
osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
if [ "${1:-}" = "--hooks" ]; then
  python3 "$ROOT/fork/remove-jarvis-hooks.py" "$HOME/.claude/settings.json" "$HOME/.codex/hooks.json"
fi
rm -rf "/Applications/Jarvis.app"
echo "Jarvis removido. Dados em ~/Library/Application Support/Jarvis (apague à mão se quiser)."
