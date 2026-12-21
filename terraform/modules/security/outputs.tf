output "alb_security_group_id" {
  description = "ALB Security Group ID"
  value       = aws_security_group.alb_security_group.id
}

output "app_security_group_id" {
  description = "Application Security Group ID"
  value       = aws_security_group.app_security_group.id
}

output "db_security_group_id" {
  description = "Database Security Group ID"
  value       = aws_security_group.db_security_group.id
}

output "app_ec2_iam_role_arn" {
  description = "Application EC2 IAM Role ARN"
  value       = aws_iam_role.app_ec2_iam_role.arn
}

output "app_ec2_iam_role_name" {
  description = "Application EC2 IAM Role Name"
  value       = aws_iam_role.app_ec2_iam_role.name
}

output "app_ec2_instance_profile_name" {
  description = "Application EC2 Instance Profile Name"
  value       = aws_iam_instance_profile.app_ec2_instance_profile.name
}

output "app_ec2_instance_profile_arn" {
  description = "Application EC2 Instance Profile ARN"
  value       = aws_iam_instance_profile.app_ec2_instance_profile.arn
}
