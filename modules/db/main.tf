# DB Subnet Group for RDS
resource "aws_db_subnet_group" "main" {
  name_prefix = "${lower(var.project_name)}-${var.environment}-"
  subnet_ids  = var.db_subnet_ids

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-db-subnet-group"
    }
  )
}

# Security Group for RDS
resource "aws_security_group" "rds" {
  name_prefix = "${lower(var.project_name)}-${var.environment}-rds-"
  description = "Security group for RDS database"
  vpc_id      = var.vpc_id

  # Allow MySQL access from app tier
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
    description     = "Allow MySQL from app tier"
  }

  # Allow MySQL access from web tier (optional, for direct queries)
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.web_security_group_id]
    description     = "Allow MySQL from web tier"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-rds-sg"
    }
  )
}

# RDS MySQL Database Instance
resource "aws_db_instance" "main" {
  identifier     = "db${lower(replace(var.project_name, "-", ""))}-${var.environment}-mysql"
  engine         = "mysql"
  engine_version = "8.0.35"
  instance_class = var.db_instance_class

  allocated_storage     = var.allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = aws_kms_key.rds.id

  db_name  = var.database_name
  username = var.master_username
  password = var.master_password

  db_subnet_group_name            = aws_db_subnet_group.main.name
  vpc_security_group_ids          = [aws_security_group.rds.id]
  publicly_accessible             = false
  multi_az                        = var.multi_az
  backup_retention_period         = var.backup_retention_period
  backup_window                   = "03:00-04:00"
  maintenance_window              = "mon:04:00-mon:05:00"
  skip_final_snapshot             = false
  final_snapshot_identifier       = "${var.project_name}-${var.environment}-mysql-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  copy_tags_to_snapshot           = true
  deletion_protection             = var.deletion_protection
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  iam_database_authentication_enabled = true
  monitoring_interval             = 60
  monitoring_role_arn             = var.rds_monitoring_role_arn

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-mysql"
    }
  )

  depends_on = [aws_kms_key.rds]
}

# KMS Key for RDS Encryption
resource "aws_kms_key" "rds" {
  description             = "KMS key for ${var.project_name}-${var.environment} RDS encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-rds-key"
    }
  )
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.project_name}-${var.environment}-rds"
  target_key_id = aws_kms_key.rds.key_id
}

# ============================================
# DynamoDB Tables
# ============================================

# DynamoDB Table for Session Storage
resource "aws_dynamodb_table" "sessions" {
  name           = "${var.project_name}-${var.environment}-sessions"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "SessionID"

  attribute {
    name = "SessionID"
    type = "S"
  }

  # Enable TTL for automatic session expiration
  ttl {
    attribute_name = "ExpiryTime"
    enabled        = true
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-sessions-table"
    }
  )
}

# DynamoDB Table for Application Data
resource "aws_dynamodb_table" "app_data" {
  name           = "${var.project_name}-${var.environment}-app-data"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "PK"
  range_key      = "SK"

  attribute {
    name = "PK"
    type = "S"
  }

  attribute {
    name = "SK"
    type = "S"
  }

  attribute {
    name = "GSI1PK"
    type = "S"
  }

  attribute {
    name = "GSI1SK"
    type = "S"
  }

  # Global Secondary Index for querying by GSI
  global_secondary_index {
    name            = "GSI1"
    hash_key        = "GSI1PK"
    range_key       = "GSI1SK"
    projection_type = "ALL"
  }


  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-app-data-table"
    }
  )
}

# KMS Key for DynamoDB Encryption
resource "aws_kms_key" "dynamodb" {
  description             = "KMS key for ${var.project_name}-${var.environment} DynamoDB encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-dynamodb-key"
    }
  )
}

resource "aws_kms_alias" "dynamodb" {
  name          = "alias/${var.project_name}-${var.environment}-dynamodb"
  target_key_id = aws_kms_key.dynamodb.key_id
}

# CloudWatch Alarms for DynamoDB
resource "aws_cloudwatch_metric_alarm" "dynamodb_sessions_read_throttling" {
  alarm_name          = "${var.project_name}-${var.environment}-dynamodb-sessions-read-throttling"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ReadThrottleEvents"
  namespace           = "AWS/DynamoDB"
  period              = "300"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "Alert when DynamoDB sessions table hits read throttling"

  dimensions = {
    TableName = aws_dynamodb_table.sessions.name
  }
}

resource "aws_cloudwatch_metric_alarm" "dynamodb_app_data_read_throttling" {
  alarm_name          = "${var.project_name}-${var.environment}-dynamodb-app-data-read-throttling"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ReadThrottleEvents"
  namespace           = "AWS/DynamoDB"
  period              = "300"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "Alert when DynamoDB app-data table hits read throttling"

  dimensions = {
    TableName = aws_dynamodb_table.app_data.name
  }
}
