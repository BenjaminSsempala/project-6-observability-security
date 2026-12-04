# Prometheus

`prometheus.yml` configures the **local** Compose stack, where targets are reached by container name (`app:3000`, `node-exporter:9100`). The EC2 copy is `ansible/roles/monitoring/files/prometheus.yml`; it uses the same job names with `localhost` targets because the monitoring containers use host networking. Both scrape every 15 seconds.

Alerting is done in Grafana, not with Prometheus rules; the rule is in `grafana/provisioning/alerting/`.

## Queries

Requests per second, per route and in total:

```promql
sum by (route) (rate(http_requests_total{job="node-app"}[1m]))
sum(rate(http_requests_total{job="node-app"}[1m]))
```

Error rate, as a percentage of requests over five minutes:

```promql
100 * (sum(rate(http_errors_total{job="node-app"}[5m])) or vector(0))
  / (sum(rate(http_requests_total{job="node-app"}[5m])) > 0)
```

p95 and average latency:

```promql
histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{job="node-app"}[5m])))
sum(rate(http_request_duration_seconds_sum{job="node-app"}[5m])) / sum(rate(http_request_duration_seconds_count{job="node-app"}[5m]))
```

## Limitations

- `http_errors_total` has no series until the first error, so the error-rate query falls back to `vector(0)`. The fallback cannot distinguish "no errors" from "metric missing"; scrape health is visible separately through `up` and the targets page.
- The denominator filters out zero traffic, so an idle app returns no data rather than a percentage. The alert treats no data as `OK`.
- `rate()` needs at least two samples per series, so the first errors of a new series can be missed or appear late. When testing the alert, generate sustained errors across several scrape intervals.
- The p95 is estimated from histogram buckets. The smallest bucket is 50 ms, so for requests that complete in a few milliseconds the p95 is reported at about 47 ms while the average is close to zero. Smaller buckets (for example 5 ms and 10 ms) would be needed to measure fast requests precisely.
- In the local Compose setup, Node Exporter shares the host PID namespace and reads the host filesystem, but its network metrics can reflect the container network namespace. On EC2 it uses host networking.
