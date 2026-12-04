# Monitoring evidence

Add screenshots of healthy Prometheus targets, the Grafana latency/request-rate/error-rate dashboard, and the alert in its triggered state. Include enough context to show the result.

## Files

| File | Shows |
|---|---|
| `local-grafana-alert-firing.png` | Local Docker Compose stack (2026-12-02): the first version of the high-error-rate alert, created in the Grafana UI, firing at about 20% errors. |
| `ec2-grafana-dashboard-error-spike.png` | EC2 Grafana (2026-12-04): provisioned dashboard with requests per second by route, error rate rising to about 33% above the 5% threshold line, and p95/average latency. |
| `ec2-grafana-alert-firing.png` | EC2 Grafana (2026-12-04): the provisioned `High error rate` rule in the Firing state during the test-error traffic. |
| `ec2-prometheus-targets.png` | Prometheus on EC2 (through the SSH tunnel): the `node-app` and `node-exporter` targets both UP. |
