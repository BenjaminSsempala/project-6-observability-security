# CloudTrail

This Terraform configuration creates the project trail and its log bucket in `eu-west-1`.

| Resource | Setting |
|---|---|
| `aws_cloudtrail.project6` | Trail `project6-trail`: management events (read and write) in this region, global service events included, log file validation enabled |
| `aws_s3_bucket.trail` | Bucket named `project6-cloudtrail-<random>`; `force_destroy` so the lab bucket can be removed with its logs |
| Public access block | All four settings on |
| Encryption | SSE-S3 (`AES256`) by default for every object |
| Lifecycle rule `archive-then-expire` | Standard-IA after 30 days, delete after 90 days |
| Bucket policy | Only `cloudtrail.amazonaws.com`, and only for this trail (`aws:SourceArn`), may read the bucket ACL and write under `AWSLogs/<account-id>/` |

The account already has an organization trail from AWS Control Tower. This project does not modify it. Because that trail already delivers the free copy of management events, this trail is a second copy and is billed per event; for a short lab the cost is a few cents.

SSE-KMS with a customer managed key would add key-level access control and key usage logging, at the cost of a KMS key and more policy setup. SSE-S3 meets the lab's encryption requirement.

## Commands

```bash
terraform init
terraform plan
terraform apply
```

## Verification

- `aws cloudtrail get-trail-status --name project6-trail` showed `IsLogging: true`; the first log files arrived within about five minutes and the first digest file within the hour.
- `aws s3api head-object` on a delivered log file returned `ServerSideEncryption: AES256`.
- Event history showed the trail's own setup (`CreateBucket`, `PutBucketEncryption`, `PutBucketPublicAccessBlock`, `PutBucketPolicy`, `PutBucketLifecycle`, `CreateTrail`, `StartLogging`) made by the lab IAM user, and calls from the EC2 instance's role.

Screenshots are in `../../evidence/aws/`.

## Cleanup

`terraform destroy` stops the trail and deletes the bucket together with its log files. Review the plan first. Event history in the console keeps 90 days of management events regardless of this trail.
