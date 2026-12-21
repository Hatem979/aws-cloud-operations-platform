resource "aws_sns_topic" "monitoring_alerts" {
  name = "${var.project_name}-${var.environment}-monitoring-alerts"

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-monitoring-alerts"
    Component = "Monitoring"
  })
}

resource "aws_sns_topic_subscription" "alert_email" {
  topic_arn = aws_sns_topic.monitoring_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}
