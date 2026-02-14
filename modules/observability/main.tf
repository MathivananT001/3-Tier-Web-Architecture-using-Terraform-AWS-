# CloudWatch Log Groups for Application Logging

resource "aws_cloudwatch_log_group" "web_tier" {
  name              = "/aws/ec2/${var.project_name}-${var.environment}-web"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-web-logs"
    }
  )
}

resource "aws_cloudwatch_log_group" "app_tier" {
  name              = "/aws/ec2/${var.project_name}-${var.environment}-app"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-app-logs"
    }
  )
}

# CloudWatch Log Groups for ALB Access Logs
resource "aws_cloudwatch_log_group" "alb" {
  name              = "/aws/alb/${var.project_name}-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-alb-logs"
    }
  )
}

# CloudWatch Dashboard for Application Monitoring
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-${var.environment}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      # ALB Metrics
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", { stat = "Average" }],
            [".", "RequestCount", { stat = "Sum" }],
            [".", "HTTPCode_Target_2XX_Count", { stat = "Sum" }],
            [".", "HTTPCode_Target_5XX_Count", { stat = "Sum" }],
            [".", "HealthyHostCount", { stat = "Average" }],
            [".", "UnHealthyHostCount", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
          title  = "Load Balancer Metrics"
        }
      },
      # EC2 CPU Utilization
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", { stat = "Average", dimensions = { AutoScalingGroupName = var.web_asg_name } }]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
          title  = "Web Tier CPU Utilization"
        }
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", { stat = "Average", dimensions = { AutoScalingGroupName = var.app_asg_name } }]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
          title  = "App Tier CPU Utilization"
        }
      },
      # RDS Metrics
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/RDS", "DatabaseConnections", { stat = "Average" }],
            [".", "CPUUtilization", { stat = "Average" }],
            [".", "FreeableMemory", { stat = "Average" }],
            [".", "DiskQueueDepth", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
          title  = "RDS Database Metrics"
        }
      },
      # DynamoDB Metrics
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/DynamoDB", "ConsumedReadCapacityUnits", { stat = "Sum", dimensions = { TableName = var.dynamodb_sessions_table_name } }],
            ["AWS/DynamoDB", "ConsumedWriteCapacityUnits", { stat = "Sum", dimensions = { TableName = var.dynamodb_sessions_table_name } }]
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
          title  = "DynamoDB Throughput"
        }
      }
    ]
  })
}

# CloudWatch Alarm for RDS CPU Utilization
resource "aws_cloudwatch_metric_alarm" "rds_cpu_utilization" {
  alarm_name          = "${var.project_name}-${var.environment}-rds-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Alert when RDS CPU utilization exceeds 80%"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-rds-cpu-alarm"
    }
  )
}

# CloudWatch Alarm for RDS Free Storage Space
resource "aws_cloudwatch_metric_alarm" "rds_free_storage" {
  alarm_name          = "${var.project_name}-${var.environment}-rds-free-storage-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "1073741824" # 1 GB in bytes
  alarm_description   = "Alert when RDS free storage space is below 1 GB"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-rds-storage-alarm"
    }
  )
}

# CloudWatch Alarm for RDS Database Connections
resource "aws_cloudwatch_metric_alarm" "rds_database_connections" {
  alarm_name          = "${var.project_name}-${var.environment}-rds-connections-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Alert when RDS database connections exceed 80"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-rds-connections-alarm"
    }
  )
}

# CloudWatch Metric Alarm for ALB Target Health
resource "aws_cloudwatch_metric_alarm" "alb_request_count_low" {
  alarm_name          = "${var.project_name}-${var.environment}-alb-request-count-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "3"
  metric_name         = "RequestCount"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "Alert when ALB request count is low (potential issue)"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-alb-request-count-alarm"
    }
  )
}

# SNS Topic for Alarms (optional - can be used for email notifications)
resource "aws_sns_topic" "alarms" {
  name_prefix = "${var.project_name}-${var.environment}-alarms-"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-alarm-topic"
    }
  )
}

# CloudWatch Log Metric Filter for Application Errors
resource "aws_cloudwatch_log_metric_filter" "app_errors" {
  name           = "${var.project_name}-${var.environment}-app-errors"
  log_group_name = aws_cloudwatch_log_group.app_tier.name
  pattern = "[ERROR]"

  metric_transformation {
    name          = "AppErrorCount"
    namespace     = "${var.project_name}/${var.environment}"
    value         = "1"
    default_value = 0
  }
}

# CloudWatch Alarm for Application Errors
resource "aws_cloudwatch_metric_alarm" "app_errors_alarm" {
  alarm_name          = "${var.project_name}-${var.environment}-app-errors-detected"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = "AppErrorCount"
  namespace           = "${var.project_name}/${var.environment}"
  period              = "300"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "Alert when application errors are detected in logs"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-app-errors-alarm"
    }
  )
}
