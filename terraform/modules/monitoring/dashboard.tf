resource "aws_cloudwatch_dashboard" "application" {
  dashboard_name = var.dashboard_name

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Infrastructure Health - ASG CPU"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          stat   = "Average"
          metrics = [
            ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", var.autoscaling_group_name]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Infrastructure Health - Memory and Root Disk"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["CWAgent", "mem_used_percent", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Average", label = "Memory used %" }],
            ["CWAgent", "disk_used_percent", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Average", label = "Root disk used %" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "EC2 Performance - Disk I/O"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["CWAgent", "diskio_read_bytes", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Sum", label = "Read bytes" }],
            ["CWAgent", "diskio_write_bytes", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Sum", label = "Write bytes" }],
            ["CWAgent", "diskio_reads", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Sum", label = "Read operations" }],
            ["CWAgent", "diskio_writes", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Sum", label = "Write operations" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "EC2 Performance - Network"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["CWAgent", "net_bytes_recv", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Sum", label = "Received bytes" }],
            ["CWAgent", "net_bytes_sent", "AutoScalingGroupName", var.autoscaling_group_name, { stat = "Sum", label = "Sent bytes" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6
        properties = {
          title  = "EC2 Performance - Memory by Current Instance"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            [
              {
                expression = "SEARCH('{CWAgent,AutoScalingGroupName,InstanceId,InstanceType} MetricName=\"mem_used_percent\" AutoScalingGroupName=\"${var.autoscaling_group_name}\"', 'Average', 300)"
                id         = "memory_by_instance"
                label      = "Memory used % by instance"
              }
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6
        properties = {
          title  = "ALB Traffic and Target Latency"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.load_balancer_arn_suffix, { stat = "Sum" }],
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.load_balancer_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { stat = "Average", yAxis = "right" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 18
        width  = 12
        height = 6
        properties = {
          title  = "ALB and Target HTTP 5XX Errors"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.load_balancer_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { stat = "Sum", label = "Target 5XX" }],
            ["AWS/ApplicationELB", "HTTPCode_ELB_5XX_Count", "LoadBalancer", var.load_balancer_arn_suffix, { stat = "Sum", label = "ALB 5XX" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 24
        width  = 12
        height = 6
        properties = {
          title  = "ALB Target Health"
          view   = "timeSeries"
          region = var.aws_region
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "HealthyHostCount", "LoadBalancer", var.load_balancer_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { stat = "Minimum" }],
            ["AWS/ApplicationELB", "UnHealthyHostCount", "LoadBalancer", var.load_balancer_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { stat = "Maximum" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 30
        width  = 12
        height = 6
        properties = {
          title  = "RDS CPU and Database Connections (1 minute)"
          view   = "timeSeries"
          region = var.aws_region
          period = 60
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Average", label = "CPU %" }],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Maximum", yAxis = "right", label = "Client connections (max)" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 30
        width  = 12
        height = 6
        properties = {
          title  = "RDS Storage and Freeable Memory"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Minimum", label = "Free storage" }],
            ["AWS/RDS", "FreeableMemory", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Average", yAxis = "right", label = "Freeable memory" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 36
        width  = 12
        height = 6
        properties = {
          title  = "RDS Read and Write Latency"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["AWS/RDS", "ReadLatency", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Average" }],
            ["AWS/RDS", "WriteLatency", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Average" }]
          ]
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 42
        width  = 8
        height = 6
        properties = {
          title  = "Gunicorn Access Logs"
          region = var.aws_region
          view   = "table"
          query  = "SOURCE '${local.application_log_groups.gunicorn_access}' | fields @timestamp, @message | sort @timestamp desc | limit 50"
        }
      },
      {
        type   = "log"
        x      = 8
        y      = 42
        width  = 8
        height = 6
        properties = {
          title  = "Gunicorn Error Logs"
          region = var.aws_region
          view   = "table"
          query  = "SOURCE '${local.application_log_groups.gunicorn_error}' | fields @timestamp, @message | sort @timestamp desc | limit 50"
        }
      },
      {
        type   = "log"
        x      = 16
        y      = 42
        width  = 8
        height = 6
        properties = {
          title  = "Application and Database Errors"
          region = var.aws_region
          view   = "table"
          query  = "SOURCE '${local.application_log_groups.application}' | filter @message like /ERROR|WARNING/ | fields @timestamp, @message | sort @timestamp desc | limit 50"
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 48
        width  = 12
        height = 6
        properties = {
          title  = "System Logs"
          region = var.aws_region
          view   = "table"
          query  = "SOURCE '${local.application_log_groups.system}' | filter @message like /ERROR|FAIL|DENIED/ | fields @timestamp, @message | sort @timestamp desc | limit 50"
        }
      }
    ]
  })
}
