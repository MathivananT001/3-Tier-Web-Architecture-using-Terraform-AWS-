terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      CreatedAt   = formatdate("YYYY-MM-DD", timestamp())
    }
  }
}

# Data source to get the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# Data source to fetch RDS master password from AWS Secrets Manager
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "rds/3tier-app/master-password"
}

# ============================================
# Network Module
# ============================================
module "network" {
  source = "../../modules/network"

  project_name                   = var.project_name
  environment                    = var.environment
  aws_region                     = var.aws_region
  vpc_cidr                       = var.vpc_cidr
  public_subnet_az1_cidr        = var.public_subnet_az1_cidr
  public_subnet_az2_cidr        = var.public_subnet_az2_cidr
  private_app_subnet_az1_cidr   = var.private_app_subnet_az1_cidr
  private_app_subnet_az2_cidr   = var.private_app_subnet_az2_cidr
  private_db_subnet_az1_cidr    = var.private_db_subnet_az1_cidr
  private_db_subnet_az2_cidr    = var.private_db_subnet_az2_cidr
  vpc_flow_logs_retention_days  = var.vpc_flow_logs_retention_days

  tags = var.tags
}

# ============================================
# IAM Module
# ============================================
module "iam" {
  source = "../../modules/iam"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  tags = var.tags
}

# ============================================
# Edge (ALB) Module
# ============================================
module "edge" {
  source = "../../modules/edge"

  project_name           = var.project_name
  environment            = var.environment
  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = [module.network.public_subnet_az1_id, module.network.public_subnet_az2_id]
  create_route53_record  = var.create_route53_record
  route53_zone_id        = var.route53_zone_id
  route53_domain_name    = var.route53_domain_name
  acm_certificate_arn    = var.acm_certificate_arn

  tags = var.tags
}

# ============================================
# App Tier Module
# ============================================
module "app" {
  source = "../../modules/app"

  project_name              = var.project_name
  environment               = var.environment
  aws_region                = var.aws_region
  vpc_id                    = module.network.vpc_id
  vpc_cidr                  = var.vpc_cidr
  subnet_ids                = [module.network.private_app_subnet_az1_id, module.network.private_app_subnet_az2_id]
  ami_id                    = data.aws_ami.amazon_linux_2.id
  app_instance_type         = var.app_instance_type
  min_size                  = var.app_min_size
  max_size                  = var.app_max_size
  desired_capacity          = var.app_desired_capacity
  iam_instance_profile_name = module.iam.ec2_instance_profile_name

  tags = var.tags
}

# ============================================
# Web Tier Module
# ============================================
module "web" {
  source = "../../modules/web"

  project_name              = var.project_name
  environment               = var.environment
  aws_region                = var.aws_region
  vpc_id                    = module.network.vpc_id
  vpc_cidr                  = var.vpc_cidr
  subnet_ids                = [module.network.public_subnet_az1_id, module.network.public_subnet_az2_id]
  ami_id                    = data.aws_ami.amazon_linux_2.id
  web_instance_type         = var.web_instance_type
  min_size                  = var.web_min_size
  max_size                  = var.web_max_size
  desired_capacity          = var.web_desired_capacity
  alb_security_group_id     = module.edge.alb_security_group_id
  target_group_arn          = module.edge.web_target_group_arn
  iam_instance_profile_name = module.iam.ec2_instance_profile_name

  tags = var.tags

  depends_on = [module.app]
}

# ============================================
# Database Module
# ============================================
module "database" {
  source = "../../modules/db"

  project_name              = var.project_name
  environment               = var.environment
  vpc_id                    = module.network.vpc_id
  db_subnet_ids             = [module.network.private_db_subnet_az1_id, module.network.private_db_subnet_az2_id]
  app_security_group_id     = module.app.app_security_group_id
  web_security_group_id     = module.web.web_security_group_id
  db_instance_class         = var.db_instance_class
  allocated_storage         = var.allocated_storage
  database_name             = var.database_name
  master_username           = var.master_username
  master_password           = data.aws_secretsmanager_secret_version.db_password.secret_string
  multi_az                  = var.multi_az
  backup_retention_period   = var.backup_retention_period
  deletion_protection       = var.deletion_protection
  rds_monitoring_role_arn   = module.iam.rds_monitoring_role_arn

  tags = var.tags

  depends_on = [module.app, module.web]
}

# ============================================
# Observability Module
# ============================================
module "observability" {
  source = "../../modules/observability"

  project_name              = var.project_name
  environment               = var.environment
  aws_region                = var.aws_region
  log_retention_days        = var.log_retention_days
  web_asg_name              = module.web.web_asg_name
  app_asg_name              = module.app.app_asg_name
  dynamodb_sessions_table_name = module.database.dynamodb_sessions_table_name
  dynamodb_app_data_table_name = module.database.dynamodb_app_data_table_name

  tags = var.tags
}
