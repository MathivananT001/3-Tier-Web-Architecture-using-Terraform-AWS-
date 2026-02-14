output "web_security_group_id" {
  description = "Security group ID of the web tier"
  value       = aws_security_group.web.id
}

output "web_asg_name" {
  description = "Name of the web tier ASG"
  value       = aws_autoscaling_group.web.name
}

output "web_asg_arn" {
  description = "ARN of the web tier ASG"
  value       = aws_autoscaling_group.web.arn
}

output "web_launch_template_id" {
  description = "ID of the web tier launch template"
  value       = aws_launch_template.web.id
}
