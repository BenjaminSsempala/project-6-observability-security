output "instance_id" {
  description = "EC2 instance ID for Systems Manager."
  value       = aws_instance.app.id
}

output "private_ip" {
  description = "Private IP for a future monitoring instance in the same VPC."
  value       = aws_instance.app.private_ip
}

output "public_ip" {
  description = "Public IPv4 address for SSH from approved controllers."
  value       = aws_instance.app.public_ip
}

output "security_group_id" {
  description = "Security group that protects the app instance."
  value       = aws_security_group.app.id
}

