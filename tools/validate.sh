#!/usr/bin/env bash
# CI mínima de `infra`: valida que la estructura documental está completa y consistente.
# No instala toolchain: solo comprueba presencia de archivos clave y ausencia de valores
# de secretos commiteados por error.
set -euo pipefail

fail=0
need() {
  if [[ -e "$1" ]]; then echo "  ✓ $1"; else echo "  ✗ FALTA $1"; fail=1; fi
}

echo "→ Archivos requeridos:"
need README.md
need secrets-catalog.md
need railway/topology.md
need railway/dev/variables.md
need railway/scripts/provision.sh
need grafana/dashboards/README.md
need .github/workflows/reusable-node-ci.yml

echo "→ Guard anti-secretos (heurística): el catálogo no debe contener valores tipo token"
# Tokens reales de GitHub/Slack/ghp; el catálogo solo debe tener NOMBRES.
if grep -REn 'gh[po]_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----' \
     --include='*.md' --include='*.sh' --include='*.toml' . ; then
  echo "  ✗ Posible secreto commiteado (ver arriba)"; fail=1
else
  echo "  ✓ Sin patrones de secreto detectados"
fi

echo "→ El diagrama de interconexión existe en el README"
grep -q 'mermaid' README.md && echo "  ✓ diagrama mermaid presente" || { echo "  ✗ falta diagrama"; fail=1; }

if [[ "$fail" -ne 0 ]]; then echo "❌ validate.sh: FAILED"; exit 1; fi
echo "✅ validate.sh: OK"
