# Project 6: Full observability & security solution

Submission workspace for extending the Project CI/CD containerized application with Prometheus, Grafana, CloudWatch, CloudTrail and GuardDuty.

**Status: local monitoring is working.** The copied CI/CD app exposes `/metrics`, and Prometheus, Node Exporter and Grafana have been tested locally. A Grafana dashboard and alert have been created in the running instance but still need to be exported to the repository. The CloudWatch log group has been created; the remaining AWS setup, evidence and report are still in progress.

The app exposes `http_requests_total` and `http_errors_total` by method, route and status code, and `http_request_duration_seconds` by method and route. Error series appear after a 5xx response; 4xx responses are counted as requests but not server errors. Metrics scrapes are excluded from these request metrics. See the [Prometheus notes](prometheus/README.md) for an error-rate query. Run the app tests with `cd app && npm test`.

For alert verification only, start the app container with `ENABLE_TEST_ERROR_ROUTE=true` and send requests to `GET /__test/error` to produce intentional 500 responses. The route is disabled by default; remove the setting and restart the container after the test.

## Target architecture

The proposed setup separates the application and monitoring services across two EC2 instances. Prometheus and Grafana run as containers on the monitoring instance.

```mermaid
flowchart LR
    User --> App

    subgraph AppEC2["Application EC2 instance"]
        App["Existing Node.js app<br/>Docker container · /metrics"]
        Node["Node Exporter<br/>host metrics"]
        App -->|container logs| Driver["Docker awslogs driver"]
    end

    subgraph MonitorEC2["Monitoring EC2 instance"]
        Prom["Prometheus"]
        Grafana["Grafana<br/>dashboards and alerts"]
        Grafana -->|queries| Prom
    end

    Prom -->|scrapes /metrics| App
    Prom -->|scrapes host metrics| Node
    Driver --> CW["CloudWatch Logs"]

    AWS["AWS account activity"] --> Trail["CloudTrail"]
    Trail --> S3["S3 bucket<br/>encryption + lifecycle policy"]
    AWS --> GD["GuardDuty<br/>security findings"]
```

- **Metrics and alerts:** Extend the application to expose `/metrics`. Prometheus scrapes the application and Node Exporter, and Grafana displays latency, requests per second and error rates. Configure an alert for an error rate above 5%, then generate errors to verify it fires.
- **Application logs:** Docker's [`awslogs` driver](https://docs.docker.com/engine/logging/drivers/awslogs/) sends container logs to CloudWatch Logs.
- **Account activity:** CloudTrail records AWS activity and delivers logs to an S3 bucket configured with encryption and a lifecycle policy.
- **Threat detection:** GuardDuty analyzes AWS activity and produces security findings. It receives an independent stream of CloudTrail management events, as described in the [GuardDuty documentation](https://docs.aws.amazon.com/guardduty/latest/ug/guardduty_data-sources.html).

After verification and evidence collection, clean up the monitoring instance and lab-created AWS resources.

## Contents

```text
app/                       Existing CI/CD application to extend
prometheus/                Scrape configuration and alert rules
grafana/                   Dashboard JSON and provisioning configuration
aws/
  cloudwatch/              Container log configuration and notes
  cloudtrail/              Trail, encrypted S3 storage and lifecycle notes
  guardduty/               Detector configuration and verification notes
evidence/
  tools/                   Tool versions and screenshots
  monitoring/              Dashboards, targets and triggered alert screenshots
  aws/                     CloudWatch, CloudTrail and GuardDuty evidence
report/                    Two-page report
```

Each folder contains guidance on what to add. Replace the starter notes with actual configurations and evidence as the lab progresses. Keep the application, configurations and evidence in this folder when publishing it as a standalone GitHub repository.

## Completion checklist

- [x] Add application metrics at `/metrics` and verify they are exposed.
- [ ] Run Prometheus and Node Exporter; configure and verify scraping of the app and host.
- [ ] Connect Grafana to Prometheus and export a dashboard showing latency, requests per second and error rates.
- [ ] Configure a high-error-rate alert above 5% and capture evidence of it firing.
- [ ] Configure Docker container logs to stream to CloudWatch Logs and capture output.
- [ ] Enable CloudTrail and GuardDuty; store trail logs in an encrypted S3 bucket with lifecycle policies.
- [ ] Verify and capture CloudTrail events and GuardDuty detection evidence.
- [ ] Record tool versions, complete the two-page report and clean up lab resources after verification.

Before publishing, remove credentials, tokens, private keys, account-sensitive information and other secrets from files and screenshots. Review AWS costs and verify the resources selected for cleanup.
