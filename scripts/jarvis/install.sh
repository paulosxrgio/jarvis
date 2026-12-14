#!/usr/bin/env bash
# Compila e instala o Jarvis em /Applications/Jarvis.app. Nunca toca no Coucou
# (outro bundle id, outro diretório de dados, outros hooks).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BUNDLE_ID="io.github.paulosxrgio.Jarvis"
TARGET="/Applications/Jarvis.app"

APP="$("$ROOT/scripts/jarvis/build.sh" | tail -1)"

if [ -d "$TARGET" ]; then
  EXISTING=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$TARGET/Contents/Info.plist" 2>/dev/null || echo "")
  if [ "$EXISTING" != "$BUNDLE_ID" ]; then
    echo "$TARGET pertence a outro app ($EXISTING). Nada foi alterado." >&2
    exit 1
  fi
fi

echo "Fechando o Jarvis…"
osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -f "$TARGET/Contents/MacOS/Jarvis" >/dev/null || break; sleep 0.5; done

echo "Instalando em $TARGET…"
rm -rf "$TARGET"
ditto "$APP" "$TARGET"
/System/Library/Frameworks/CoreServices.framework/Versions/Current/Frameworks/LaunchServices.framework/Versions/Current/Support/lsregister -f "$TARGET" || true
open "$TARGET"
echo "Pronto. Para abrir com o macOS: Jarvis → Configurações → Geral → Abrir ao iniciar o Mac."
