output "web_log_group_name" {
  description = "Name of the web tier CloudWatch log group"
  value       = aws_cloudwatch_log_group.web_tier.name
}

output "app_log_group_name" {
  description = "Name of the app tier CloudWatch log group"
  value       = aws_cloudwatch_log_group.app_tier.name
}

output "alb_log_group_name" {
  description = "Name of the ALB CloudWatch log group"
  value       = aws_cloudwatch_log_group.alb.name
}

output "dashboard_url" {
  description = "URL to the CloudWatch dashboard"
  value       = "https://console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for alarms"
  value       = aws_sns_topic.alarms.arn
}
