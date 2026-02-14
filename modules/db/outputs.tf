output "rds_endpoint" {
  description = "RDS database endpoint"
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "rds_database_name" {
  description = "Name of the database"
  value       = aws_db_instance.main.db_name
}

output "rds_hostname" {
  description = "RDS database hostname"
  value       = aws_db_instance.main.address
}

output "rds_port" {
  description = "RDS database port"
  value       = aws_db_instance.main.port
}

output "rds_resource_id" {
  description = "RDS resource ID"
  value       = aws_db_instance.main.resource_id
}

output "dynamodb_sessions_table_name" {
  description = "Name of the DynamoDB sessions table"
  value       = aws_dynamodb_table.sessions.name
}

output "dynamodb_sessions_table_arn" {
  description = "ARN of the DynamoDB sessions table"
  value       = aws_dynamodb_table.sessions.arn
}

output "dynamodb_app_data_table_name" {
  description = "Name of the DynamoDB app-data table"
  value       = aws_dynamodb_table.app_data.name
}

output "dynamodb_app_data_table_arn" {
  description = "ARN of the DynamoDB app-data table"
  value       = aws_dynamodb_table.app_data.arn
}

output "rds_security_group_id" {
  description = "Security group ID of RDS"
  value       = aws_security_group.rds.id
}
