output "app_security_group_id" {
  description = "Security group ID of the app tier"
  value       = aws_security_group.app.id
}

output "app_asg_name" {
  description = "Name of the app tier ASG"
  value       = aws_autoscaling_group.app.name
}

output "app_asg_arn" {
  description = "ARN of the app tier ASG"
  value       = aws_autoscaling_group.app.arn
}

output "app_nlb_arn" {
  description = "ARN of the internal NLB for app tier"
  value       = aws_lb.app_internal.arn
}

output "app_nlb_dns_name" {
  description = "DNS name of the internal NLB"
  value       = aws_lb.app_internal.dns_name
}

output "app_target_group_arn" {
  description = "ARN of the app target group"
  value       = aws_lb_target_group.app.arn
}
