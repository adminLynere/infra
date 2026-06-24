# Railway — matriz de variables (entorno `dev`)

> **Solo nombres y forma de la referencia. NUNCA valores.** Los valores se setean en
> Railway → Settings → Variables de cada servicio. Secretos: ver `../../secrets-catalog.md`.

## api

```
PORT                                   = (inyectada por Railway)
API_PREFIX                             = api
CORS_ORIGIN                            = ${{WEB_ORIGIN}}
DATABASE_URL                           = ${{Postgres.DATABASE_URL}}?connection_limit=1&pool_timeout=10
DIRECT_URL                             = ${{Postgres.DATABASE_URL}}
REDIS_URL                              = (Upstash serverless)
KEYCLOAK_BASE_URL                      = https://auth.lynere.com
KEYCLOAK_AUDIENCE                      = lynere-api
KEYCLOAK_ADMIN_*                       = (secreto)
OTEL_EXPORTER_OTLP_ENDPOINT / _HEADERS = (Grafana Cloud — agente 02)
```

> El `?connection_limit=1&pool_timeout=10` deja que Prisma cierre conexiones idle para que el
> App Sleeping sea efectivo (el pool abierto cuenta como tráfico saliente).

## web

```
PORT          = (inyectada por Railway)
API_BASE_URL  = https://api.lynere.com
KEYCLOAK_BASE_URL = https://auth.lynere.com
```

## keycloak (usa Postgres-Keycloak dedicado)

```
KC_DB         = postgres
KC_DB_URL     = jdbc:postgresql://${{Postgres-Keycloak.PGHOST}}:${{Postgres-Keycloak.PGPORT}}/${{Postgres-Keycloak.PGDATABASE}}
KC_DB_USERNAME = ${{Postgres-Keycloak.PGUSER}}
KC_DB_PASSWORD = ${{Postgres-Keycloak.PGPASSWORD}}
KC_HOSTNAME   = https://auth.lynere.com    # sin dominio: KC_HOSTNAME_STRICT=false
KC_HTTP_PORT  = 8080                        # fijar target port 8080 en Networking
KC_BOOTSTRAP_ADMIN_USERNAME = admin         # secreto
KC_BOOTSTRAP_ADMIN_PASSWORD = ********       # secreto, NO en git
```

## paperclip

```
CODEX_HOME    = /root/.codex                # volumen paperclip-volume
# (pull de la imagen privada GHCR requiere PAT read:packages en Railway)
```
