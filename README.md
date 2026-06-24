# infra

> El **pegamento** del ecosistema agentic de Lynere: Railway config-as-code por entorno,
> workflows de GitHub Actions reutilizables (`workflow_call`), scripts de provisión,
> dashboards de Grafana as-code y el **catálogo de secretos** (nombres + dónde viven, nunca
> valores). No contiene secretos ni código de producto.

Repo privado de `adminLynere`. Autonomía de cambios: **L2** (PRs contra `main`, merge = aprobación humana).

## El ecosistema en una imagen

Tres capas (modelo confirmado en Notion — *Lynere OS*):

1. **Notion** = panel humano + control plane (wiki, organigrama, cola de aprobaciones).
   Las acciones críticas **no** se ejecutan desde aquí.
2. **Paperclip** = organización agentic (trabajadores, departamentos, tickets, heartbeats,
   budgets, memoria). Self-host en Railway.
3. **Agent Tool Gateway** = frontera técnica de seguridad (permisos por herramienta,
   presupuestos, idempotencia, auditoría). Convierte toda acción **L4** en una *Approval
   Request* de Notion.

```mermaid
flowchart TB
  subgraph human["👤 Humano"]
    Marc["Marc / operadores"]
  end

  subgraph notion["📋 Notion — control plane"]
    direction LR
    Approvals["Approval Requests"]
    WorkItems["Work Items"]
    Registry["Agent / Tool Registry"]
    Incidents["Incident Board"]
    ActionLog["Agent Action Log"]
  end

  subgraph paperclip["🧠 Paperclip — organización agentic (Railway)"]
    Agents["Agentes (CEO/CTO/Product/Docs/Cost) + Codex CLI"]
  end

  subgraph gateway["🛡️ Agent Tool Gateway — frontera L3/L4"]
    Policy["allowlist · budgets · idempotencia · audit"]
  end

  subgraph app["⚙️ App + infra (Railway)"]
    API["api (NestJS)"]
    Web["web (Angular)"]
    KC["keycloak"]
    PG[("Postgres x2")]
  end

  subgraph obs["📈 Observabilidad"]
    Grafana["Grafana Cloud (OTel)"]
  end

  Marc -->|aprueba/dirige| notion
  notion <-->|notion-sync: Work Items↔issues, ADR↔docs| GH["GitHub (repos)"]
  Agents -->|toda acción crítica| Policy
  Policy -->|acción L4| Approvals
  Policy -->|L0-L3 permitido| app
  Agents -->|publican estado| notion
  app -->|OTLP| Grafana
  Grafana -->|alerta| Incidents
  Policy -->|audit trail| ActionLog
```

**Regla de oro:** *todos* los agentes consumen el **Gateway** para acciones críticas y
publican su estado en **Notion**. Ningún agente toca producción, secretos o `main` sin
aprobación humana explícita (L4).

## Repos del ecosistema

| Repo | Rol | Estado |
| --- | --- | --- |
| [`infra`](https://github.com/adminLynere/infra) | Este repo. Pegamento: Railway as-code, CI reutilizable, secrets catalog, Grafana as-code. | scaffolding |
| [`agent-tool-gateway`](https://github.com/adminLynere/agent-tool-gateway) | Frontera técnica L3/L4 (NestJS). Casa final; arranca en `lynere/`. | skeleton |
| [`notion-sync`](https://github.com/adminLynere/notion-sync) | Worker Notion↔GitHub (Work Items, ADR, Incidents). Casa final; arranca en `lynere/`. | skeleton |
| [`paperclip`](https://github.com/adminLynere/paperclip) | Self-host de Paperclip + Codex CLI (Dockerfile `USER root`). Casa del workflow GHCR. | scaffolding |
| `lynere` (monorepo) | App de producto (api/web/keycloak) + libs. | activo |

## Estructura

```
infra/
├── railway/            # config-as-code Railway: topología + provisión + variables (sin valores)
│   ├── topology.md     # servicio → repo → config path → healthcheck → sleep
│   ├── dev/variables.md
│   └── scripts/provision.sh
├── .github/workflows/
│   ├── reusable-node-ci.yml   # workflow_call: lint + build + test (pnpm/Nx)
│   └── ci.yml                 # valida la estructura de este repo
├── grafana/dashboards/        # dashboards as-code (los entrega el agente 02)
├── tools/validate.sh
├── secrets-catalog.md         # nombres + ubicación, NUNCA valores
└── README.md
```

## Notas de arquitectura

- **Config-as-code de Railway se lee POR SERVICIO desde el repo del servicio**: `api`/`web`/
  `keycloak` desde el monorepo `lynere` (`apps/*/railway.toml`, `docker/keycloak/railway.toml`);
  `paperclip` desde el repo `paperclip`. Por eso este repo **documenta la topología y la
  provisión** en lugar de duplicar los TOML (evita drift). Ver `railway/topology.md`.
- **Dashboards Grafana as-code**: los produce el agente 02 (Grafana Cloud + OTel). Esta
  carpeta es su destino.
- **Secretos**: solo el catálogo (nombres + dónde viven). Los valores viven en `.env`
  (gitignored), variables de usuario de Windows, y Railway/GitHub Environments.

## Flujo de ramas (gobernanza)

`feature/* → development → main` (misma convención que `lynere`). PRs **contra `development`**;
`development` integra y se promociona a `main` (release). **Merge a `main` = aprobación humana**
(gobernanza L4). El plan free de la org no permite branch protection en repos privados, así que la
regla se aplica **por convención**, no por enforcement de GitHub. La CI corre en `main` y `development`.
