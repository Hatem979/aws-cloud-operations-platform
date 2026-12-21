variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the ALB and Target Group will operate"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets used by the ALB"

  type = list(string)

  validation {
    condition     = length(var.public_subnet_ids) == 2
    error_message = "The ALB must be deployed across exactly two public subnets."
  }
}

variable "alb_security_group_id" {
  description = "ID of the ALB security group"
  type        = string
}

variable "common_tags" {
  description = "Common tags applied to all ALB resources"
  type        = map(string)
  default     = {}
}