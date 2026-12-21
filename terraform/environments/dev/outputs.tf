output "vpc_id" {
  description = "VPC ID"
  value       = module.networking.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR"
  value       = module.networking.vpc_cidr
}

output "availability_zones" {
  description = "Selected Availability Zones"
  value       = module.networking.availability_zones
}

output "public_subnet_ids" {
  description = "Public Subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_web_subnet_ids" {
  description = "Private Web Subnet IDs"
  value       = module.networking.private_web_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Private Database Subnet IDs"
  value       = module.networking.private_db_subnet_ids
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = module.networking.nat_gateway_ids
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = module.networking.internet_gateway_id
}


output "alb_security_group_id" {
  value = module.security.alb_security_group_id
}

output "app_security_group_id" {
  value = module.security.app_security_group_id
}

output "db_security_group_id" {
  value = module.security.db_security_group_id
}


output "app_ec2_iam_role_arn" {
  value = module.security.app_ec2_iam_role_arn
}

output "app_ec2_instance_profile_name" {
  value = module.security.app_ec2_instance_profile_name
}

output "app_launch_template_id" {
  value = module.compute.launch_template_id
}

output "app_launch_template_version" {
  value = module.compute.launch_template_latest_version
}

output "application_ami_id" {
  value = module.compute.application_ami_id
}

output "app_autoscaling_group_name" {
  value = module.compute.autoscaling_group_name
}

output "app_autoscaling_group_arn" {
  value = module.compute.autoscaling_group_arn
}

output "app_cpu_scaling_policy_arn" {
  value = module.compute.cpu_scaling_policy_arn
}
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.alb.alb_arn
}

output "alb_target_group_arn" {
  description = "ARN of the ALB Target Group"
  value       = module.alb.target_group_arn
}

output "database_endpoint" {
  description = "RDS database endpoint"
  value       = module.database.db_endpoint
}

output "database_port" {
  description = "RDS database port"
  value       = module.database.db_port
}

output "database_name" {
  description = "Application database name"
  value       = module.database.db_name
}

output "database_master_secret_arn" {
  description = "RDS master credentials secret ARN"
  value       = module.database.db_master_user_secret_arn
}

output "application_database_secret_arn" {
  description = "Application database secret ARN"
  value       = module.database.app_database_secret_arn
}

output "artifacts_bucket_name" {
  description = "Application artifacts S3 bucket name"
  value       = module.s3.artifacts_bucket_name
}

output "artifacts_bucket_arn" {
  description = "Application artifacts S3 bucket ARN"
  value       = module.s3.artifacts_bucket_arn
}

output "s3_gateway_endpoint_id" {
  description = "S3 Gateway VPC Endpoint ID"
  value       = module.s3.s3_gateway_endpoint_id
}

output "monitoring_dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = module.monitoring.dashboard_name
}

output "monitoring_alert_topic_arn" {
  description = "SNS topic ARN for monitoring alarms"
  value       = module.monitoring.alert_topic_arn
}

output "application_log_group_names" {
  description = "CloudWatch log groups for application and Gunicorn logs"
  value       = module.monitoring.log_group_names
}
