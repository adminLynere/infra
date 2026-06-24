# Railway — topología (config-as-code)

> Railway lee la config-as-code **por servicio**, desde el repo del servicio, en su *Config
> Path*. No hay un único TOML multi-servicio. Este documento es el mapa; los TOML viven en
> sus repos (fuente de verdad), no aquí (evita drift).

## Proyecto

- Project `lynere`: `d2e12eb4-3aec-40f1-bc3a-82bd8eb11bc4`
- Entornos: `dev` (`bb18c127-8d79-4959-a176-34cecd33bb24`), + `staging` / `production` (diseñados aparte).

## Servicios

| Servicio | Repo (Config lo lee de) | Config Path | Dockerfile | Root Dir | Healthcheck | App Sleeping |
| --- | --- | --- | --- | --- | --- | --- |
| `api` | `adminLynere/lynere` | `apps/api/railway.toml` | `apps/api/Dockerfile` | `/` | `/api` | ✅ ON |
| `web` | `adminLynere/lynere` | `apps/web/railway.toml` | `apps/web/Dockerfile` | `/` | `/health` | ✅ ON |
| `keycloak` | `adminLynere/lynere` | `docker/keycloak/railway.toml` | `docker/keycloak/Dockerfile` | `/` | `/realms/master` | ✅ ON |
| `paperclip` | `adminLynere/paperclip` | `railway.toml` | `Dockerfile` | `/` | — | ⛔ OFF (siempre ON) |

`paperclip` no duerme: orquesta agentes y sus heartbeats/cron no deben pausarse. `api`/`web`/
`keycloak` duermen tras ~10 min sin tráfico saliente y despiertan al primer GET.

### Service IDs (entorno dev)

- paperclip `931a5318-7340-4525-a83c-862e161fbc5f`
- api `5232a60c-…` · web `a3126125-…` · keycloak `1b1cc4a7-…`

## Plugins gestionados (sin Dockerfile)

- **Postgres** (app) → `DATABASE_URL` para Prisma.
- **Postgres-Keycloak** (dedicado, aislado de las migraciones de app).
- **Redis** = Upstash serverless (no plugin de Railway).

## Volúmenes

- `paperclip-volume` montado en `/root/.codex` (persiste el login de Codex entre reinicios/sleeps).

## Gotcha de autenticación

El `RAILWAY_TOKEN` del `.env` es un **project token inválido** que *shadowea* el token de
cuenta bueno. Para actuar como la cuenta: `env -u RAILWAY_TOKEN railway ...`, o leer
`~/.railway/config.json` (`user.accessToken`) y llamar GraphQL en
`https://backboard.railway.com/graphql/v2`. Las queries `project`/`projects` requieren token
de **cuenta** (un project token da "Not Authorized").

## Despliegue

- `staging`/`production`: GitHub Actions dispara **deploy hooks** por servicio
  (`deploy-staging.yml` / `deploy-production.yml`); el job `migrate` corre
  `prisma migrate deploy` antes del deploy.
- `keycloak`: fuera del pipeline de Actions → integración GitHub de Railway (auto-deploy) o
  hook manual (servicio de cambio lento).
- `paperclip`: **deploy por pull** de la imagen GHCR (ver repo `paperclip`).
