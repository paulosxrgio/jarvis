#!/usr/bin/env bash
# Compila o Jarvis (Apple Silicon) a partir do project.yml do Coucou, sem tocar no Coucou.
#
#   ./scripts/jarvis/build.sh            # Release (uso diário)
#   CONFIG=Debug ./scripts/jarvis/build.sh
#
# Assinatura: defina JARVIS_TEAM_ID (Xcode → Settings → Accounts → seu Team ID; uma Apple
# Account gratuita basta) em fork/local.env para o macOS manter as permissões entre builds.
# Sem ele, o app é assinado ad hoc e o macOS pode pedir as permissões de novo a cada build.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CONFIG="${CONFIG:-Release}"
[ -f "$ROOT/fork/local.env" ] && set -a && . "$ROOT/fork/local.env" && set +a

for tool in xcodegen xcodebuild python3; do
  command -v "$tool" >/dev/null || { echo "Falta '$tool'. Veja docs/jarvis/INSTALACAO.md." >&2; exit 1; }
done
[ "$(uname -m)" = "arm64" ] || echo "Aviso: o Jarvis é configurado para Apple Silicon (arm64)." >&2

cd "$ROOT/NotchBuddy"
DUMP="$(mktemp -t jarvis-spec).json"
trap 'rm -f "$DUMP"' EXIT
xcodegen dump --spec project.yml --type json > "$DUMP"
python3 "$ROOT/fork/make-jarvis-catalog.py" Resources/Localizable.xcstrings JarvisResources/Localizable.xcstrings
python3 "$ROOT/fork/make-jarvis-spec.py" "$DUMP" jarvis.json
xcodegen generate --spec jarvis.json --quiet

echo "Compilando Jarvis ($CONFIG)…"
xcodebuild -project Jarvis.xcodeproj -scheme Jarvis -configuration "$CONFIG" \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath "$ROOT/build/jarvis/DerivedData" \
  ${JARVIS_TEAM_ID:+-allowProvisioningUpdates} -quiet build

APP="$ROOT/build/jarvis/DerivedData/Build/Products/$CONFIG/Jarvis.app"
[ -d "$APP" ] || { echo "Build terminou sem $APP" >&2; exit 1; }
# Nenhum asset protegido do Coucou pode estar no pacote (LICENSE-ASSETS.md).
python3 "$ROOT/fork/check-bundle.py" "$APP" "$ROOT/NotchBuddy"
echo "$APP"
