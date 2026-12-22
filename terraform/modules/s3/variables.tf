variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "vpc_id" {
  description = "ID of the project VPC"
  type        = string
}

variable "private_route_table_ids" {
  description = "Private web route table IDs for S3 Gateway Endpoint"
  type        = list(string)

  validation {
    condition     = length(var.private_route_table_ids) >= 1
    error_message = "At least one private route table ID is required."
  }
}

variable "app_ec2_role_name" {
  description = "IAM role name attached to application EC2 instances"
  type        = string
}

variable "common_tags" {
  description = "Common tags passed from root module"
  type        = map(string)
  default     = {}
}
