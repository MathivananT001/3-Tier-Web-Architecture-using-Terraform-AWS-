variable "project_name" {
  description = "Project name to be used as a common prefix for resource naming"
  type        = string
  default     = "3tier-app"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    Owner   = "DevOps Team"
    CostCenter = "Engineering"
  }
}

# ============================================
# Network Variables
# ============================================
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_az1_cidr" {
  description = "CIDR block for public subnet in AZ1 (web tier)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_az2_cidr" {
  description = "CIDR block for public subnet in AZ2 (web tier)"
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
  description = "VPC Flow Logs retention period in CloudWatch"
  type        = number
  default     = 7
}

# ============================================
# Web Tier Variables
# ============================================
variable "web_instance_type" {
  description = "Instance type for web tier"
  type        = string
  default     = "t2.micro"
}

variable "web_min_size" {
  description = "Minimum number of web instances"
  type        = number
  default     = 2
}

variable "web_max_size" {
  description = "Maximum number of web instances"
  type        = number
  default     = 4
}

variable "web_desired_capacity" {
  description = "Desired number of web instances"
  type        = number
  default     = 2
}

# ============================================
# App Tier Variables
# ============================================
variable "app_instance_type" {
  description = "Instance type for app tier"
  type        = string
  default     = "t2.micro"
}

variable "app_min_size" {
  description = "Minimum number of app instances"
  type        = number
  default     = 2
}

variable "app_max_size" {
  description = "Maximum number of app instances"
  type        = number
  default     = 4
}

variable "app_desired_capacity" {
  description = "Desired number of app instances"
  type        = number
  default     = 2
}

# ============================================
# Database Variables
# ============================================
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage for RDS in GB"
  type        = number
  default     = 20
}

variable "database_name" {
  description = "Name of the initial database"
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Master username for RDS"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "master_password" {
  description = "Master password for RDS (set via tfvars or environment)"
  type        = string
  sensitive   = true
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment for RDS"
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Number of days to retain database backups"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection for RDS"
  type        = bool
  default     = true
}

# ============================================
# Observability Variables
# ============================================
variable "log_retention_days" {
  description = "CloudWatch log retention period in days"
  type        = number
  default     = 7
}

# ============================================
# Route53 / DNS Variables
# ============================================
variable "create_route53_record" {
  description = "Whether to create Route53 DNS record for ALB"
  type        = bool
  default     = false
}

variable "route53_zone_id" {
  description = "Route53 hosted zone ID"
  type        = string
  default     = ""
}

variable "route53_domain_name" {
  description = "Domain name for Route53 record"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener (optional)"
  type        = string
  default     = ""
}
