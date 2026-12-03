# Prometheus

`prometheus.yml` configures local scrape targets for the application and Node Exporter. A high-error-rate alert was created and tested in Grafana; its configuration and evidence still need to be exported to the repository.

## Error-rate query

This candidate Grafana query calculates the overall percentage of requests that are HTTP 5xx errors over five minutes. It uses the `node-app` scrape job from `prometheus.yml`.

```promql
100 * (sum(rate(http_errors_total{job="node-app"}[5m])) or vector(0))
  / (sum(rate(http_requests_total{job="node-app"}[5m])) > 0)
```

The fallback supplies zero when no error rate series is available. The denominator filters out zero traffic, so an idle app returns no data rather than a percentage. The local Grafana alert compares the percentage with `> 5`; it still needs to be exported and verified in the final environment.

`rate()` needs at least two samples per series. A newly created error series has no sample from before its first error, so the first errors can be missed or temporarily appear as zero. The fallback also cannot distinguish an absent error series from a missing error metric; monitor scrape health separately with `up`. When testing the alert, generate sustained errors across multiple scrape intervals.
