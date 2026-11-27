# Project 6: Full observability & security solution

Submission workspace for extending the Project CI/CD containerized application with Prometheus, Grafana, CloudWatch, CloudTrail and GuardDuty.

**Status: starter structure only.** The app is copied from the local `cicd-jenkins-pipeline` project; it does not yet expose `/metrics`. Monitoring and AWS services have not been configured or verified, and evidence and the report still need to be added.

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

- [ ] Add application metrics at `/metrics` and verify they are exposed.
- [ ] Run Prometheus and Node Exporter; configure and verify scraping of the app and host.
- [ ] Connect Grafana to Prometheus and export a dashboard showing latency, requests per second and error rates.
- [ ] Configure a high-error-rate alert above 5% and capture evidence of it firing.
- [ ] Configure Docker container logs to stream to CloudWatch Logs and capture output.
- [ ] Enable CloudTrail and GuardDuty; store trail logs in an encrypted S3 bucket with lifecycle policies.
- [ ] Verify and capture CloudTrail events and GuardDuty detection evidence.
- [ ] Record tool versions, complete the two-page report and clean up lab resources after verification.

Before publishing, remove credentials, tokens, private keys, account-sensitive information and other secrets from files and screenshots. Review AWS costs and verify the resources selected for cleanup.
