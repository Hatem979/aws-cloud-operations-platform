output "dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.application.dashboard_name
}

output "alert_topic_arn" {
  description = "SNS topic ARN used by monitoring alarms"
  value       = aws_sns_topic.monitoring_alerts.arn
}

output "log_group_names" {
  description = "CloudWatch log groups for application and Gunicorn logs"
  value = {
    for name, log_group in aws_cloudwatch_log_group.application : name => log_group.name
  }
}
