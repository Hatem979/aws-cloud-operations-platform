resource "aws_cloudwatch_metric_alarm" "ec2_high_cpu" {
  alarm_name          = "${var.project_name}-${var.environment}-ec2-high-cpu"
  alarm_description   = "Average EC2 CPU utilization in the application ASG is high."
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = var.ec2_cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = var.autoscaling_group_name
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-ec2-high-cpu"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "memory_high" {
  alarm_name          = "${var.project_name}-${var.environment}-memory-high"
  alarm_description   = "Average application ASG memory usage is high."
  namespace           = "CWAgent"
  metric_name         = "mem_used_percent"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = var.memory_used_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = var.autoscaling_group_name
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-memory-high"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "disk_usage_high" {
  alarm_name          = "${var.project_name}-${var.environment}-disk-usage-high"
  alarm_description   = "Average application ASG root disk usage is high."
  namespace           = "CWAgent"
  metric_name         = "disk_used_percent"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = var.disk_used_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = var.autoscaling_group_name
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-disk-usage-high"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "${var.project_name}-${var.environment}-unhealthy-targets"
  alarm_description   = "At least one ALB target has been unhealthy for two periods."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "UnHealthyHostCount"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.load_balancer_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-unhealthy-targets"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "healthy_targets_low" {
  alarm_name          = "${var.project_name}-${var.environment}-healthy-targets-low"
  alarm_description   = "ALB healthy target count is below the configured minimum."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HealthyHostCount"
  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.minimum_healthy_targets
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.load_balancer_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-healthy-targets-low"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "target_5xx_high" {
  alarm_name          = "${var.project_name}-${var.environment}-target-5xx-high"
  alarm_description   = "Application targets returned excessive HTTP 5XX responses."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.target_5xx_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.load_balancer_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-target-5xx-high"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx_high" {
  alarm_name          = "${var.project_name}-${var.environment}-alb-5xx-high"
  alarm_description   = "The ALB returned excessive HTTP 5XX responses."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_ELB_5XX_Count"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.alb_5xx_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.load_balancer_arn_suffix
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-alb-5xx-high"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "rds_high_cpu" {
  alarm_name          = "${var.project_name}-${var.environment}-rds-high-cpu"
  alarm_description   = "RDS average CPU utilization is high."
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = var.rds_cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = var.db_instance_identifier
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-rds-high-cpu"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  alarm_name          = "${var.project_name}-${var.environment}-rds-connections-high"
  alarm_description   = "RDS database connection count is high."
  namespace           = "AWS/RDS"
  metric_name         = "DatabaseConnections"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.rds_connections_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = var.db_instance_identifier
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-rds-connections-high"
    Component = "Monitoring"
  })
}

resource "aws_cloudwatch_metric_alarm" "rds_free_storage_low" {
  alarm_name          = "${var.project_name}-${var.environment}-rds-free-storage-low"
  alarm_description   = "RDS free storage is below the configured threshold."
  namespace           = "AWS/RDS"
  metric_name         = "FreeStorageSpace"
  statistic           = "Minimum"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.rds_free_storage_threshold_bytes
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = var.db_instance_identifier
  }

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-rds-free-storage-low"
    Component = "Monitoring"
  })
}
