variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private web subnet IDs for Auto Scaling Group"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) == 2
    error_message = "Exactly two private web subnet IDs are required."
  }
}

variable "app_security_group_id" {
  description = "Application Security Group ID"
  type        = string
}

variable "instance_profile_name" {
  description = "IAM Instance Profile name for EC2"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of EC2 instances"
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Initial desired number of EC2 instances"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of EC2 instances"
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= 2
    error_message = "Maximum capacity must be at least 2."
  }
}

variable "cpu_target_value" {
  description = "Target average CPU utilization percentage"
  type        = number
  default     = 50
}

variable "target_group_arns" {
  description = "ALB Target Group ARNs to attach to the Auto Scaling Group"
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "Common tags from Root Module"
  type        = map(string)
  default     = {}
}

variable "artifact_bucket_name" {
  description = "S3 bucket containing application artifacts"
  type        = string
}

variable "release_parameter_name" {
  description = "SSM parameter name containing the active application release key"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of the application database secret"
  type        = string
}

variable "cloudwatch_log_group_names" {
  description = "CloudWatch log group names for application and Gunicorn logs"
  type        = map(string)
}
