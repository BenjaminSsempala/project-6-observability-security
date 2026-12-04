output "trail_name" {
  description = "Name of the lab CloudTrail trail."
  value       = aws_cloudtrail.project6.name
}

output "bucket_name" {
  description = "S3 bucket that stores the trail's log files."
  value       = aws_s3_bucket.trail.id
}
