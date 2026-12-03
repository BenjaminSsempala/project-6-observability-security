resource "aws_cloudwatch_log_group" "app" {
  name              = "/project6/app"
  log_group_class   = "STANDARD"
  retention_in_days = 7

  tags = {
    Project = "project-6-observability-security"
  }
}
