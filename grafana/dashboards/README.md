# Dashboards

`app-observability.json` is the `Project 6 app` dashboard (uid `project6-app`). It is provisioned into the EC2 Grafana by the Ansible `monitoring` role and can also be imported into any Grafana with a Prometheus data source whose uid is `prometheus`.

| Panel | Query |
|---|---|
| Requests per second | `sum by (route) (rate(http_requests_total{job="node-app"}[1m]))` and the overall `sum(...)` |
| Error rate | Five-minute 5xx percentage, with a red threshold line at 5% |
| Latency | p95 from `histogram_quantile(0.95, ...)` and the average from `_sum / _count` |
