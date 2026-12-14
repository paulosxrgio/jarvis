#!/usr/bin/env bash
# Roda todos os testes do projeto (os do Coucou e os do Jarvis) e resume o resultado.
#   ./scripts/jarvis/test.sh            # tudo
#   ./scripts/jarvis/test.sh jarvis     # só os testes do Jarvis
# No macOS todos devem passar. Em Linux (sem AppKit/CryptoKit) 9 testes do Coucou não compilam:
# veja docs/jarvis/TESTES.md.
set -uo pipefail
cd "$(dirname "$0")/../.."
FILTER="${1:-}"
pass=0; fail=0; failed=()
run() {
  local name="$1"; shift
  if out=$("$@" 2>&1); then pass=$((pass + 1)); printf '  ok    %s\n' "$name"
  else fail=$((fail + 1)); failed+=("$name"); printf '  FALHA %s\n' "$name"; printf '%s\n' "$out" | tail -5 | sed 's/^/        /'; fi
}
for t in scripts/test-*.sh; do
  [ -n "$FILTER" ] && [[ "$t" != *"$FILTER"* ]] && continue
  run "$t" bash "$t"
done
for t in scripts/test-jarvis-*.py scripts/test-localization.py scripts/test-whats-new.py; do
  [ -f "$t" ] || continue
  [ -n "$FILTER" ] && [[ "$t" != *"$FILTER"* ]] && continue
  run "$t" python3 "$t"
done
echo
echo "Resultado: $pass passaram, $fail falharam."
[ "$fail" -eq 0 ] || { printf '  %s\n' "${failed[@]}"; exit 1; }
