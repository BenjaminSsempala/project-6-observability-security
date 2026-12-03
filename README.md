# Project 6: Full observability and security solution

This project extends a containerized Node.js web application with monitoring, centralized logging and AWS security services. It combines Prometheus and Grafana for application and host visibility with CloudWatch Logs, CloudTrail and GuardDuty for operational logging and security monitoring.

## Architecture

The target architecture separates the application host from the monitoring host. The application exposes Prometheus metrics; Node Exporter provides host metrics; Prometheus collects them; and Grafana displays them and evaluates the high-error-rate alert. Docker forwards container output to CloudWatch Logs. CloudTrail delivers account activity logs to an encrypted S3 bucket, while GuardDuty analyzes AWS activity for potential threats.

```mermaid
flowchart LR
    User --> App
    subgraph Application host
        App["Node.js app · /metrics"]
        Node["Node Exporter"]
        App -->|container output| Logs["Docker awslogs driver"]
    end
    subgraph Monitoring host
        Prom["Prometheus"]
        Grafana["Grafana"]
        Grafana -->|queries| Prom
    end
    Prom -->|scrapes| App
    Prom -->|scrapes| Node
    Logs --> CloudWatch["CloudWatch Logs"]
    Activity["AWS account activity"] --> CloudTrail["CloudTrail"]
    CloudTrail --> S3["Encrypted S3 log bucket"]
    Activity --> GuardDuty["GuardDuty findings"]
```

The planned deployment uses Terraform for AWS infrastructure, Ansible to configure the EC2 host over SSH, and Jenkins to build and publish the container image and deploy it over SSH. SSH access is configured; the end-to-end deployment workflow remains to be tested.

## Monitoring

The Express app exposes `/metrics` using `prom-client`. Requests to the metrics endpoint are excluded from application request measurements.

| Metric | Purpose | Labels |
|---|---|---|
| `http_requests_total` | Counts HTTP requests | method, route, status code |
| `http_errors_total` | Counts HTTP 5xx responses | method, route, status code |
| `http_request_duration_seconds` | Histogram of request duration | method, route |

The local Prometheus configuration scrapes the app and Node Exporter every 15 seconds. Grafana uses Prometheus as a provisioned data source. A dashboard has been created locally with requests per second, p95 request latency and error-rate panels. A Grafana-managed alert was tested with an error rate above 5% and a one-minute pending period.

The error-rate query and its limitations are documented in [prometheus/README.md](prometheus/README.md). In particular, new labeled error series require multiple scrapes before `rate()` can calculate a rate. The p95 latency is an estimate from histogram buckets. In the local Compose setup, Node Exporter shares the host PID namespace and reads the host filesystem, but network metrics can reflect the container network namespace.

The application also has an opt-in test endpoint, `/__test/error`, which returns a deliberate 500 response when `ENABLE_TEST_ERROR_ROUTE=true`. It is disabled by default.

## Logging and security

- **CloudWatch Logs:** Terraform defines `/project6/app` in `eu-west-1` with seven-day retention. An optional Compose configuration selects Docker's `awslogs` driver. Log delivery was verified on an earlier EC2 test instance, which has since been removed; the current EC2 deployment workflow is being revised.
- **CloudTrail:** Account activity logging and delivery to an encrypted S3 bucket with a lifecycle policy are planned.
- **GuardDuty:** Threat detection and verification of findings are planned.

CloudTrail and GuardDuty have not yet been configured or verified for this project. The current application emits a startup log, but does not yet log each HTTP request.

## Project structure

```text
app/                         Express application, Dockerfile and tests
compose.yaml                 Local app, Prometheus, Node Exporter and Grafana
compose.cloudwatch.yaml      Optional CloudWatch logging override
prometheus/                  Scrape configuration and monitoring notes
grafana/                     Data source provisioning and dashboard location
aws/cloudwatch/              Log group Terraform configuration
aws/cloudtrail/              CloudTrail work area
aws/guardduty/               GuardDuty work area
evidence/                    Monitoring, tool and AWS evidence locations
report/                      Two-page report work area
```

## Current status

Local monitoring and the high-error-rate alert have been exercised with generated traffic. The Grafana dashboard and alert configuration have not yet been exported into the repository. The AWS log group exists, but the final EC2 deployment and end-to-end logging workflow are not yet complete. CloudTrail, GuardDuty, submission evidence and the report remain in progress.

The previous EC2 test instance and its app-package bucket were removed. A replacement host was prepared with Ansible; Ansible and Jenkins now connect to it over SSH. The S3 bucket used earlier for Ansible Systems Manager transfers has been removed. Infrastructure and local development resources may incur charges until cleaned up.
