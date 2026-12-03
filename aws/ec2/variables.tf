variable "aws_region" {
  description = "Region containing the lab VPC and CloudWatch log group."
  type        = string
  default     = "eu-west-1"
}

variable "instance_type" {
  description = "EC2 instance type for the application host."
  type        = string
  default     = "t3.small"
}

variable "log_group_name" {
  description = "Existing CloudWatch Logs group for application output."
  type        = string
  default     = "/project6/app"
}

variable "ssh_allowed_cidrs" {
  description = "Public IPv4 addresses of approved SSH controllers, each as a /32 CIDR."
  type        = list(string)

  validation {
    condition     = length(var.ssh_allowed_cidrs) > 0 && alltrue([for cidr in var.ssh_allowed_cidrs : can(cidrnetmask(cidr)) && endswith(cidr, "/32")])
    error_message = "Provide at least one valid IPv4 /32 CIDR for an approved controller."
  }
}
