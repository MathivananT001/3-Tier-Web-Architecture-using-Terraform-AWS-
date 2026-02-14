variable "project_name" {
  description = "Project name to be used as a common prefix for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention period in days"
  type        = number
  default     = 7
}

variable "web_asg_name" {
  description = "Name of the web tier ASG"
  type        = string
}

variable "app_asg_name" {
  description = "Name of the app tier ASG"
  type        = string
}

variable "dynamodb_sessions_table_name" {
  description = "Name of DynamoDB sessions table"
  type        = string
}

variable "dynamodb_app_data_table_name" {
  description = "Name of DynamoDB app-data table"
  type        = string
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}
