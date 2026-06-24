# Grafana dashboards (as-code)

Destino de los dashboards de Grafana Cloud versionados como código. Los **produce el
agente 02** (`02-grafana-cloud-otel.md`): OTel desde `apps/api` → Grafana Cloud, dashboards +
alertas, y la regla *alerta → Incident* (Notion).

Formato esperado: JSON exportado de Grafana (uno por dashboard), provisionado vía API con
`GRAFANA_SERVICE_ACCOUNT_TOKEN` (ver `secrets-catalog.md`). Aún vacío: pendiente del agente 02.
