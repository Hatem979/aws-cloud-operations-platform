variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}
variable "instance_type" {
  description = "Application EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum Auto Scaling capacity"
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Desired Auto Scaling capacity"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum Auto Scaling capacity"
  type        = number
  default     = 4
}

variable "cpu_target_value" {
  description = "Target average CPU utilization"
  type        = number
  default     = 50
}

variable "application_artifact_key" {
  description = "S3 key of the application release to deploy"
  type        = string

  validation {
    condition     = can(regex("^artifacts/releases/[^/]+/app\\.tar\\.gz$", var.application_artifact_key))
    error_message = "Artifact key must match artifacts/releases/<version>/app.tar.gz."
  }
}

variable "monitoring_dashboard_name" {
  description = "CloudWatch dashboard name for the application environment"
  type        = string
  default     = "aws-cloud-operations-platform-dev-monitoring"
}

variable "alert_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention period for application logs"
  type        = number
  default     = 30
}

variable "ec2_cpu_threshold" {
  description = "Average ASG EC2 CPU utilization alarm threshold"
  type        = number
  default     = 80
}

variable "memory_used_threshold" {
  description = "ASG average memory used percentage alarm threshold"
  type        = number
  default     = 85
}

variable "disk_used_threshold" {
  description = "ASG average root disk used percentage alarm threshold"
  type        = number
  default     = 85
}

variable "minimum_healthy_targets" {
  description = "Minimum healthy ALB target count before alarming"
  type        = number
  default     = 2
}

variable "target_5xx_threshold" {
  description = "Target HTTP 5XX responses per five-minute period before alarming"
  type        = number
  default     = 5
}

variable "alb_5xx_threshold" {
  description = "ALB HTTP 5XX responses per five-minute period before alarming"
  type        = number
  default     = 5
}

variable "rds_cpu_threshold" {
  description = "RDS average CPU utilization alarm threshold"
  type        = number
  default     = 80
}

variable "rds_connections_threshold" {
  description = "RDS database connection count alarm threshold"
  type        = number
  default     = 100
}

variable "rds_free_storage_threshold_bytes" {
  description = "RDS free storage alarm threshold in bytes"
  type        = number
  default     = 2147483648
}
