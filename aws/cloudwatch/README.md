# CloudWatch Logs

The Terraform configuration in this folder defines a Standard log group named `/project6/app` in `eu-west-1` with seven-day retention. Change the region with `-var='aws_region=...'` if needed. This step only creates the log group; Docker log streaming and its IAM permissions are configured separately.

The configuration is split into `versions.tf` (Terraform and provider versions), `provider.tf` (AWS provider), `variables.tf` (inputs), `main.tf` (the log group), and `outputs.tf` (values shown after creation). Terraform reads these files together as one configuration.

From this folder, initialize Terraform and review the proposed changes:

```bash
terraform init
terraform validate
terraform plan
```

After reviewing the plan, `terraform apply` creates the resources. If the log group already exists, import it into this Terraform state before applying instead of trying to create a duplicate.

Terraform stores its state locally in this folder. Do not commit state files or credentials. After collecting the lab evidence, `terraform destroy` deletes resources managed by this configuration, including the log group and its log events. Review the destroy plan before confirming.

Record the Docker log driver, host permissions and verification steps here as they are implemented. Put redacted evidence in `../../evidence/aws/`.
