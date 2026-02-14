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

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_az1_cidr" {
  description = "CIDR block for public subnet in AZ1"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_az2_cidr" {
  description = "CIDR block for public subnet in AZ2"
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_app_subnet_az1_cidr" {
  description = "CIDR block for private app subnet in AZ1"
  type        = string
  default     = "10.0.11.0/24"
}

variable "private_app_subnet_az2_cidr" {
  description = "CIDR block for private app subnet in AZ2"
  type        = string
  default     = "10.0.12.0/24"
}

variable "private_db_subnet_az1_cidr" {
  description = "CIDR block for private database subnet in AZ1"
  type        = string
  default     = "10.0.21.0/24"
}

variable "private_db_subnet_az2_cidr" {
  description = "CIDR block for private database subnet in AZ2"
  type        = string
  default     = "10.0.22.0/24"
}

variable "vpc_flow_logs_retention_days" {
  description = "Retention period for VPC Flow Logs in CloudWatch"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}
