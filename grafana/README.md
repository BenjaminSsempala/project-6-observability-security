# Grafana

The EC2 Grafana is configured entirely from files in this folder. The Ansible `monitoring` role copies them to the host and mounts them into the Grafana container; Grafana loads them at startup.

| File | Purpose | Mounted at |
|---|---|---|
| `dashboards/app-observability.json` | The `Project 6 app` dashboard: requests per second, error rate, latency | `/etc/grafana/dashboards` |
| `provisioning/dashboards/dashboards.yml` | Loads every dashboard in that folder into the `Project 6` folder | `/etc/grafana/provisioning/dashboards` |
| `provisioning/alerting/high-error-rate.yml` | The `High error rate` alert rule | `/etc/grafana/provisioning/alerting` |
| `provisioning/datasources/prometheus.yml` | Prometheus data source for the **local** Compose stack (`http://prometheus:9090`) | used by `compose.yaml` |

The EC2 data source is `ansible/roles/monitoring/files/datasource.yml`; it is the same except that it points to `http://localhost:9090`. Both use the uid `prometheus`, which the dashboard and alert reference.

Provisioned dashboards and rules cannot be edited from the UI (`allowUiUpdates: false`). To change them, edit the files and re-run the playbook; Ansible restarts Grafana when any of them change.

## Alert rule

| Step | Meaning |
|---|---|
| `A` | Instant PromQL query: percentage of requests over the last five minutes that returned 5xx |
| `C` | Threshold: `A` is above 5 |
| `condition: C` | The rule is firing when `C` is true |

The rule is evaluated every minute and must stay true for one minute (`for: 1m`) before it fires. With no traffic the query returns no data, which is treated as `OK`. No contact point is configured; the alert state is visible in Grafana's alerting pages.

## Local Grafana

The local Compose stack still uses only the data source provisioning. The first version of the dashboard and alert was built in its UI; the provisioned files replace those.
