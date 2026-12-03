# Application EC2 host

This Terraform configuration defines a `t3.micro` Amazon Linux 2023 instance in the default VPC in `eu-west-1`, with an encrypted 16 GiB root volume and an IAM role for Systems Manager and writing to the existing `/project6/app` CloudWatch log group.

The SSH security group rules require a non-empty list of approved public IPv4 addresses, each in `/32` CIDR form, passed as `ssh_allowed_cidrs`. The instance receives a public IP for SSH and outbound connectivity. Do not open SSH to the whole internet. The existing instance was created without an EC2 key pair; before connecting by SSH, install a chosen public key on the host through the existing Systems Manager connection, or deliberately recreate it with a key pair. Protect the private key and verify the host key through a trusted channel.

Terraform manages the host, network and IAM resources; it does not install Docker, package the app, or deploy a container. Ansible configures the host, and Jenkins builds, pushes and deploys the image over SSH. The SSH change is not applied until the plan has been reviewed and applied.

## Review infrastructure

The CloudWatch log group is managed separately in `../cloudwatch/` and must exist first. From this folder, with your actual controller address substituted:

```bash
terraform init
terraform validate
terraform plan -var='ssh_allowed_cidrs=["CONTROLLER_PUBLIC_IP/32"]'
```

Include the Jenkins worker's public IP as another `/32` if it differs from the Ansible controller's. Apply only the reviewed changes. EC2, its public IPv4 address and EBS storage can incur charges. When the lab is finished, review and apply `terraform destroy` in this folder. The separately managed CloudWatch log group is not deleted by this stack. Terraform state is local; do not commit state or credentials.
