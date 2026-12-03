output "log_group_name" {
  description = "CloudWatch log group for application container logs."
  value       = aws_cloudwatch_log_group.app.name
}
