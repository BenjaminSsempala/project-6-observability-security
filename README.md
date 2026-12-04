# Project 6: Full observability and security solution

This project extends a containerized Node.js web application with monitoring, centralized logging and AWS security services. Prometheus and Grafana provide application and host visibility; CloudWatch Logs, CloudTrail and GuardDuty provide operational logging and security monitoring.

## Architecture

Everything runs in `eu-west-1`. Jenkins (on the controller machine) builds, scans and deploys the app; Ansible configures the EC2 host and runs the monitoring stack on it; Terraform manages the AWS resources.

![Architecture: the controller runs Jenkins, Ansible and Terraform; Jenkins pushes the image to Docker Hub and deploys it to EC2 over SSH; on EC2, Prometheus scrapes the app and Node Exporter and Grafana queries Prometheus; the app logs to CloudWatch; CloudTrail writes to an encrypted S3 bucket; GuardDuty analyses account activity](docs/architecture.png)

Read it left to right:

1. **Controller laptop.** Jenkins pushes each build's image to Docker Hub and deploys it to EC2 over SSH; Ansible configures the host over SSH; Terraform provisions the AWS resources; the browser reaches Grafana and Prometheus through an SSH tunnel.
2. **Docker Hub** stores `project6-app:BUILD`, which the EC2 host pulls.
3. **EC2, top row:** Grafana queries Prometheus with PromQL, Prometheus scrapes the app and Node Exporter, and the app's output goes to CloudWatch Logs through the `awslogs` driver.
4. **AWS services, bottom row:** CloudTrail delivers log files and digests to the encrypted S3 bucket, and GuardDuty analyses account activity.

This is a UML deployment diagram: 3D boxes are nodes (devices, execution environments, containers and AWS services), solid lines are communication paths labelled with their protocol, and dashed arrows are dependencies. The source is [docs/architecture.puml](docs/architecture.puml); edit it and re-render with `java -DPLANTUML_LIMIT_SIZE=8192 -jar plantuml.jar -tpng docs/architecture.puml` (the size limit stops PlantUML cropping the wide image).

| Component | Where it runs | Managed by |
|---|---|---|
| App container | EC2, port 3000 (not open in the security group) | Jenkins `Deploy to EC2` stage |
| Prometheus, Node Exporter, Grafana | EC2, host networking, bound to `127.0.0.1` | Ansible `monitoring` role |
| Dashboard and alert rule | Grafana provisioning files in this repo | Ansible copies them to the host |
| EC2 host, security group, IAM role | AWS | Terraform `aws/ec2/` |
| Log group `/project6/app` | CloudWatch Logs | Terraform `aws/cloudwatch/` |
| Trail and encrypted log bucket | CloudTrail, S3 | Terraform `aws/cloudtrail/` |
| GuardDuty detector | AWS (enabled before this lab) | Not managed by this project |

### Design decisions

- **Monitoring on the app host.** The lab allows Prometheus on a new instance or in a container. Running it as a container on the same host keeps every port except SSH closed: Prometheus scrapes `localhost`, and Grafana is reached through an SSH tunnel. The trade-off is that the monitoring stops with the host, so it cannot alert on the host itself being down. The instance was resized from `t3.micro` to `t3.small` to give the four containers enough memory.
- **Host networking.** Jenkins starts the app with `docker run`, outside any Compose network, so the monitoring containers use the host network and reach the app and each other on `localhost`. Each monitoring service listens on `127.0.0.1` only.
- **SSH instead of Systems Manager.** Ansible and Jenkins connect over SSH with a project-specific key. The security group allows port 22 only from the controller's public IP, and host keys were verified through Systems Manager before first use. The rule needs updating when the controller's IP changes.
- **Grafana as code.** The dashboard JSON, dashboard provider and alert rule are provisioned from files, so the EC2 Grafana matches the repository and the dashboard JSON is the submitted copy.
- **Existing account services.** The account already has an organization CloudTrail trail (Control Tower) and a GuardDuty detector. This project adds its own trail and bucket, uses the existing detector, and does not modify either organization resource.

## Monitoring

The Express app exposes `/metrics` using `prom-client`. Requests to the metrics endpoint are excluded from application request measurements.

| Metric | Purpose | Labels |
|---|---|---|
| `http_requests_total` | Counts HTTP requests | method, route, status code |
| `http_errors_total` | Counts HTTP 5xx responses | method, route, status code |
| `http_request_duration_seconds` | Histogram of request duration (buckets 0.05 s to 5 s) | method, route |

The [dashboard](grafana/dashboards/app-observability.json) has three panels: requests per second (per route and total), 5xx error rate with a 5% threshold line, and p95 and average latency. The [alert rule](grafana/provisioning/alerting/high-error-rate.yml) fires when the five-minute error rate stays above 5% for one minute. The queries and their limitations are in [prometheus/README.md](prometheus/README.md).

The application has an opt-in test endpoint, `/__test/error`, which returns a deliberate 500 response when `ENABLE_TEST_ERROR_ROUTE=true`. It is disabled in normal deployments and was enabled only while testing the alert.

## Logging and security

- **CloudWatch Logs:** the deploy stage runs the app with Docker's `awslogs` driver. Output goes to `/project6/app` (seven-day retention), one log stream per container. The instance role can only create streams and put events in that log group.
- **CloudTrail:** `project6-trail` records management events in `eu-west-1`, including global service events, with log file validation. Logs go to a private S3 bucket encrypted with SSE-S3; a lifecycle rule moves them to Standard-IA after 30 days and deletes them after 90.
- **GuardDuty:** the account's existing detector is used. Its one real finding and three generated sample findings are recorded in [evidence/aws/](evidence/aws/); sample findings are labelled as samples.

## Pipeline

The [Jenkinsfile](Jenkinsfile) runs: validate the `EC2_HOST` parameter, checkout, unit tests in Docker, build, Trivy scan (fails on fixable HIGH or CRITICAL vulnerabilities), push to Docker Hub, deploy to EC2 over SSH, and a health check that polls `/health` on the host. The registry login and the EC2 SSH key are Jenkins credentials (`registry_creds`, `ec2_ssh`).

## Project structure

```text
app/                          Express application, Dockerfile and tests
Jenkinsfile                   CI/CD pipeline with SSH deployment and health check
compose.yaml                  Local app, Prometheus, Node Exporter and Grafana
compose.cloudwatch.yaml       Optional local CloudWatch logging override
prometheus/                   Local scrape configuration and query notes
grafana/                      Dashboard JSON and provisioning (data source, dashboards, alerting)
ansible/                      Playbook with docker and monitoring roles
aws/ec2/                      EC2 host, security group and IAM role (Terraform)
aws/cloudwatch/               Log group (Terraform)
aws/cloudtrail/               Trail and encrypted, lifecycle-managed S3 bucket (Terraform)
aws/guardduty/                GuardDuty notes (existing detector)
docs/                         UML deployment diagram (PlantUML source and PNG)
evidence/                     Screenshots and command output
report/                       Two-page report
```

## Running it

1. Create the log group (`aws/cloudwatch/`), then the EC2 host with your controller IP (`aws/ec2/`), then the trail (`aws/cloudtrail/`). Each folder's README has the commands.
2. Configure the host and start the monitoring stack from `ansible/` (see [ansible/README.md](ansible/README.md)).
3. Run the Jenkins pipeline with `EC2_HOST` set to the instance's public IP.
4. Open an SSH tunnel to reach Grafana and Prometheus:

```bash
ssh -i ansible/.ssh/project6_ed25519 -N -L 13001:127.0.0.1:3001 -L 19090:127.0.0.1:9090 ec2-user@EC2_PUBLIC_IP
```

Grafana is then at http://localhost:13001 and Prometheus at http://localhost:19090.

## Status and cleanup

All parts of the lab have been deployed and verified; evidence is in [evidence/](evidence/) and the write-up in [report/REPORT.md](report/REPORT.md). The AWS resources are being kept running for review. Afterwards, destroy them in this order: `aws/cloudtrail/`, `aws/ec2/`, then `aws/cloudwatch/` (`terraform destroy` in each, after reviewing the plan), and archive the GuardDuty sample findings. The GuardDuty detector was enabled before this lab and stays on. EC2, its public IPv4 address, EBS storage and the second CloudTrail copy incur charges until then.
