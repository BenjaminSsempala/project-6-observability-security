# AWS evidence

Add redacted CloudWatch log output, CloudTrail events and S3 configuration, and GuardDuty findings. Clearly label sample findings. Remove sensitive account details and secrets before publishing.

## Files

| File | Shows |
|---|---|
| `ec2-container-running-version-3.png` | The app container on EC2 after Jenkins build 3, and the app reporting `"version":"3"`. The public IP shown was replaced when the instance was resized. |
| `cloudwatch-logs-app-startup.png` | `aws logs tail` showing the container's startup line in the `/project6/app` log group, delivered by the Docker `awslogs` driver. |
| `cloudtrail-trail-details.png` | `project6-trail` logging to the project bucket, single-region, log file validation enabled, SSE-S3 (no KMS key). |
| `cloudtrail-event-history.png` | Event history with the trail and bucket setup calls (`CreateBucket`, `PutBucketEncryption`, `PutBucketPublicAccessBlock`, `PutBucketPolicy`, `PutBucketLifecycle`, `CreateTrail`, `StartLogging`) by the lab IAM user, and calls from the EC2 instance. |
| `guardduty-existing-finding-cli.png` | The account's one **real** GuardDuty finding: `Stealth:S3/ServerAccessLoggingDisabled`, severity 2.0, from October 2026 and unrelated to this lab. |
| `guardduty-existing-finding-console.png` | The same real finding in the GuardDuty console (Low). The resource column shows the ID of the temporary access key that made the change; access key IDs are not secrets, and `ASIA` keys are short-lived session credentials. |
| `guardduty-sample-findings.png` | GuardDuty console with four active findings: the three generated **[SAMPLE]** findings (port probe and SSH brute force, Low; Bitcoin DNS, High) against the non-existent instance `i-99999999`, and the one real finding. |

The account name and ID, access key ID, browser tabs and bookmarks are blurred in the console screenshots. The lab IAM user name is left visible in event history because it shows who made each change.
