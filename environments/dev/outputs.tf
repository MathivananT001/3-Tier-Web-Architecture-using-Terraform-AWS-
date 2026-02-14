output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.edge.alb_dns_name
}

output "rds_endpoint" {
  description = "RDS database endpoint"
  value       = module.database.rds_endpoint
  sensitive   = true
}

output "rds_hostname" {
  description = "RDS database hostname"
  value       = module.database.rds_hostname
}

output "dynamodb_sessions_table" {
  description = "DynamoDB sessions table name"
  value       = module.database.dynamodb_sessions_table_name
}

output "dynamodb_app_data_table" {
  description = "DynamoDB app-data table name"
  value       = module.database.dynamodb_app_data_table_name
}

output "web_asg_name" {
  description = "Web tier Auto Scaling Group name"
  value       = module.web.web_asg_name
}

output "app_asg_name" {
  description = "App tier Auto Scaling Group name"
  value       = module.app.app_asg_name
}

output "cloudwatch_dashboard_url" {
  description = "CloudWatch dashboard URL for monitoring"
  value       = module.observability.dashboard_url
}

output "web_log_group" {
  description = "CloudWatch log group for web tier"
  value       = module.observability.web_log_group_name
}

output "app_log_group" {
  description = "CloudWatch log group for app tier"
  value       = module.observability.app_log_group_name
}

output "session_manager_access" {
  description = "Access to EC2 instances via Session Manager (no SSH needed)"
  value       = "Use AWS Systems Manager Session Manager to connect to instances"
}
