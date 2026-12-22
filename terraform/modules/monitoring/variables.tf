variable "project_name" {
  description = "Project name used in monitoring resource names"
  type        = string
}

variable "environment" {
  description = "Environment name used in monitoring resource names"
  type        = string
}

variable "aws_region" {
  description = "AWS Region containing the monitored resources"
  type        = string
}

variable "dashboard_name" {
  description = "CloudWatch dashboard name"
  type        = string
}

variable "alert_email" {
  description = "Email subscription endpoint for monitoring alerts"
  type        = string
  sensitive   = true
}

variable "app_ec2_role_name" {
  description = "Existing EC2 application IAM role name"
  type        = string
}

variable "autoscaling_group_name" {
  description = "Existing application Auto Scaling Group name"
  type        = string
}

variable "load_balancer_arn_suffix" {
  description = "Existing ALB ARN suffix used by CloudWatch dimensions"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "Existing target group ARN suffix used by CloudWatch dimensions"
  type        = string
}

variable "db_instance_identifier" {
  description = "Existing RDS DB instance identifier"
  type        = string
}

variable "log_retention_days" {
  description = "Retention in days for application CloudWatch log groups"
  type        = number
}

variable "ec2_cpu_threshold" {
  description = "Average ASG EC2 CPU utilization alarm threshold"
  type        = number
}

variable "memory_used_threshold" {
  description = "ASG average memory used percentage alarm threshold"
  type        = number
}

variable "disk_used_threshold" {
  description = "ASG average root disk used percentage alarm threshold"
  type        = number
}

variable "minimum_healthy_targets" {
  description = "Minimum healthy ALB target count before alarming"
  type        = number
}

variable "target_5xx_threshold" {
  description = "Target HTTP 5XX responses per five-minute period before alarming"
  type        = number
}

variable "alb_5xx_threshold" {
  description = "ALB HTTP 5XX responses per five-minute period before alarming"
  type        = number
}

variable "rds_cpu_threshold" {
  description = "RDS average CPU utilization alarm threshold"
  type        = number
}

variable "rds_connections_threshold" {
  description = "RDS database connection count alarm threshold"
  type        = number
}

variable "rds_free_storage_threshold_bytes" {
  description = "RDS free storage alarm threshold in bytes"
  type        = number
}

variable "common_tags" {
  description = "Common tags passed from the root module"
  type        = map(string)
  default     = {}
}
