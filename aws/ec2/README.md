# Application EC2 host

This Terraform configuration defines a `t3.small` Amazon Linux 2023 instance in the default VPC in `eu-west-1`, with an encrypted 16 GiB gp3 root volume, IMDSv2 required, and an IAM role for Systems Manager and for writing to the existing `/project6/app` CloudWatch log group. The instance was first created as a `t3.micro` and resized in place to fit the monitoring containers alongside the app.

The security group has no inbound rules except SSH from the addresses in `ssh_allowed_cidrs`, which must be a non-empty list of `/32` CIDRs. The app (3000) and the monitoring services are not exposed; they are reached on the host or through an SSH tunnel. Outbound traffic is allowed.

Terraform manages the host, network and IAM resources only. Ansible configures Docker and the monitoring stack, and Jenkins deploys the app container over SSH.

## Commands

The CloudWatch log group (`../cloudwatch/`) must exist first. From this folder, with the controller's current public IP:

```bash
curl -4 https://checkip.amazonaws.com
terraform init
terraform validate
terraform plan -var='ssh_allowed_cidrs=["CONTROLLER_PUBLIC_IP/32"]'
terraform apply -var='ssh_allowed_cidrs=["CONTROLLER_PUBLIC_IP/32"]'
```

## Operational notes

- **Controller IP changes.** If SSH times out, the controller's public IP has probably changed. Re-run the apply with the new `/32`; this replaces the rule without restarting the instance.
- **Instance IP changes.** Stopping and starting the instance (for example to resize it) assigns a new public IP. The SSH host key stays the same because it lives on the root volume. Update the Ansible inventory, your `known_hosts`, the Jenkins user's `known_hosts`, and the `EC2_HOST` build parameter.
- **SSH key.** The instance was created without an EC2 key pair. The project key's public half was added to `ec2-user`'s `authorized_keys` through Systems Manager, and the host key was read the same way before the first SSH connection.

## Cleanup

EC2, its public IPv4 address and EBS storage incur charges. When the lab is finished, review and apply `terraform destroy` in this folder (with the same `ssh_allowed_cidrs` variable). The CloudWatch log group is managed separately and is not deleted by this stack. Terraform state is local; do not commit state or credentials.
