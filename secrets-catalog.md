# Secrets catalog

> **Solo nombres y ubicación. NUNCA valores.** Este archivo documenta qué secretos existen
> y dónde viven, para auditoría y onboarding. Los valores reales viven en `.env` (gitignored),
> variables de usuario de Windows, Railway Variables y GitHub Environments.

## Convenciones

- Un secreto vive en **exactamente una fuente de verdad**; el resto la referencian.
- Rotación: ante sospecha de fuga, rotar en la fuente y propagar. Registrar en *Incident Board* (Notion).
- Prohibido commitear `.env` o pegar valores en PRs/issues/Notion (gobernanza L4).

## Inventario

| Secreto (nombre) | Para qué | Fuente de verdad | Consumido por |
| --- | --- | --- | --- |
| `GITHUB_TOKEN` / `GH_TOKEN` | API GitHub (entorno) | `.env` / Windows env | scripts locales. **No** crea repos/PRs (scope limitado). |
| PAT classic `admin:org` (keyring) | crear repos/branch protection en la org | keyring `gh` | ops manuales (`env -u GH_TOKEN gh ...`). **No** va a Railway. |
| PAT classic `read:packages` | pull de imágenes GHCR privadas | Railway Variables (servicio paperclip) | Railway deploy del servicio `paperclip`. |
| `NOTION_TOKEN` | API Notion (control plane) | `.env` / Windows env | notion-sync, scripts intake. |
| `NOTION_DATABASE_ID` | DS por defecto Notion | `.env` | notion-sync. |
| `RAILWAY_TOKEN` | token Railway | `.env` (⚠️ project token inválido que *shadowea* el de cuenta) | usar `env -u RAILWAY_TOKEN railway ...` o `~/.railway/config.json`. |
| `NEON_API_KEY` | API Neon (legacy) | `.env` | migración histórica. |
| `DATABASE_URL` / `DIRECT_URL` / `SHADOW_DATABASE_URL` | Postgres app (Prisma) | Railway Variables (ref `${{Postgres.*}}`) + `.env` local | api, prisma migrate. |
| `POSTGRES_MCP_URL` | MCP Postgres | `.env` | MCP local. |
| `REDIS_URL` / `REDIS_*` | Redis (Upstash serverless) | `.env` / Railway Variables | api. |
| `GRAFANA_SERVICE_ACCOUNT_NAME` / `_TOKEN` | Grafana Cloud (OTel push, dashboards as-code) | `.env` / GitHub secret | agente 02, OTel exporter. |
| `SENTRY_AUTH_TOKEN` / `SENTRY_ORG` / `SENTRY_PROJECT` / `SENTRY_DSN*` | Sentry | `.env` / Railway Variables | api, web. |
| `KEYCLOAK_*` / `KC_BOOTSTRAP_ADMIN_*` | Identity Provider | Railway Variables (servicio keycloak) | keycloak, api (validación JWT). |
| `R2_*` | Cloudflare R2 (storage) | `.env` / Railway Variables | api. |
| `PAPERCLIP_API_KEY` | API key del agente **CEO** de Paperclip | `.env` | scripts de operación Paperclip (`/api/agents/me`, heartbeat). |
| `NX_CLOUD_ACCESS_TOKEN` | Nx Cloud (cache CI) | `.env` / GitHub secret | CI del monorepo. |
| `JWT_*` | firma/validación JWT app | Railway Variables / `.env` | api. |

## Secretos de GitHub Environments (deploy)

Derivados de `deploy-staging.yml` / `deploy-production.yml` del monorepo. Crear en
**Settings → Environments → {staging|production}** del repo `lynere`:

| Secret | Origen | Job |
| --- | --- | --- |
| `STAGING_DATABASE_URL` / `PRODUCTION_DATABASE_URL` | connection string Postgres (app) Railway | `migrate` |
| `RAILWAY_API_{STAGING\|PRODUCTION}_DEPLOY_HOOK_URL` | deploy hook servicio `api` | `deploy` |
| `RAILWAY_WEB_{STAGING\|PRODUCTION}_DEPLOY_HOOK_URL` | deploy hook servicio `web` | `deploy` |
| `{STAGING\|PRODUCTION}_API_HEALTH_URL` | `https://api.../api` | `smoke` |
| `{STAGING\|PRODUCTION}_WEB_ROOT_URL` (o `_WEB_HEALTH_URL`) | `https://www.../` o `/health` | `smoke` |
| `{STAGING\|PRODUCTION}_API_TENANT_SMOKE_URL` | endpoint smoke tenancy | `smoke` (opcional) |
| `{STAGING\|PRODUCTION}_API_AUTH_SMOKE_URL` | endpoint smoke auth/RBAC | `smoke` (opcional) |

## Secretos de GitHub Actions del ecosistema (repos nuevos)

| Secret | Repo | Para qué |
| --- | --- | --- |
| `GITHUB_TOKEN` (automático) | `paperclip` | login GHCR + push de la imagen (`packages: write`). |
| `NOTION_TOKEN` | `notion-sync` | sync Work Items↔issues, ADR↔docs, Incidents↔postmortems. |
| `GRAFANA_SERVICE_ACCOUNT_TOKEN` | `infra` (cuando aplique) | publicar dashboards as-code. |
