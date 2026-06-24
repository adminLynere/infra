#!/usr/bin/env bash
# Provisión de Railway (referencia / fallback CLI). Idempotente donde es posible.
# Preferido: Railway MCP (interactivo). Este script documenta la secuencia equivalente.
#
# Gotcha: el RAILWAY_TOKEN del .env es un project token inválido que shadowea el de cuenta.
# Ejecuta siempre con: env -u RAILWAY_TOKEN bash provision.sh   (o `railway login` antes).
set -euo pipefail

if [[ -n "${RAILWAY_TOKEN:-}" ]]; then
  echo "⚠️  RAILWAY_TOKEN está seteado y puede shadowear el token de cuenta." >&2
  echo "    Re-ejecuta:  env -u RAILWAY_TOKEN bash $0" >&2
  exit 1
fi

command -v railway >/dev/null || { echo "❌ railway CLI no encontrado" >&2; exit 1; }

echo "→ Proyecto + entornos"
railway init -n lynere || true
railway environment new staging || true

echo "→ Plugins Postgres (app + keycloak) por entorno"
railway add --database postgres   # app  -> "Postgres"
railway add --database postgres   # kc   -> renombrar a "Postgres-Keycloak" en el dashboard

cat <<'EOF'
→ Servicios: conectar GitHub y fijar Config Path por servicio (Settings → Config):
    api       repo adminLynere/lynere      apps/api/railway.toml
    web       repo adminLynere/lynere      apps/web/railway.toml
    keycloak  repo adminLynere/lynere      docker/keycloak/railway.toml   (target port 8080)
    paperclip repo adminLynere/paperclip   railway.toml                   (volumen /root/.codex)
  Root Directory = "/" en todos. Variables: ver railway/dev/variables.md.
EOF
