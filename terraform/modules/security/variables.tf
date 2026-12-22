variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "application_release_parameter_arn" {
  description = "ARN of the application release SSM parameter"
  type        = string
}

variable "common_tags" {
  description = "Common tags shared across all modules"
  type        = map(string)
  default     = {}
}
