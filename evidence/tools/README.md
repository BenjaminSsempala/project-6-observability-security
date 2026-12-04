# Tool evidence

Add screenshots or version output for Prometheus, Grafana and the AWS services used. Name files clearly and describe what each demonstrates.

## Versions used

| Tool | Version | Source |
|---|---|---|
| Prometheus | 3.15.1 | `prom/prometheus:v3.15.1` image |
| Node Exporter | 1.9.1 | `quay.io/prometheus/node-exporter:v1.9.1` image |
| Grafana | 13.3.2 | `grafana/grafana:13.3.2` image |
| Trivy | 0.76.1 | `aquasec/trivy:0.76.1` image in the Jenkinsfile |
| AWS services | CloudWatch Logs, CloudTrail, GuardDuty, S3 | eu-west-1 |

`versions.txt` is the captured output: version strings from the running containers and the AWS CLI, and the status of each AWS service. The account ID is replaced with `<account-id>`.
