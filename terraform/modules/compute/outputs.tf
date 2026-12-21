output "launch_template_id" {
  description = "Application Launch Template ID"
  value       = aws_launch_template.app_launch_template.id
}

output "launch_template_latest_version" {
  description = "Latest Launch Template version"
  value       = aws_launch_template.app_launch_template.latest_version
}

output "application_ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  value       = nonsensitive(data.aws_ssm_parameter.amazon_linux_2023_ami.value)
}

output "autoscaling_group_name" {
  description = "Application Auto Scaling Group name"
  value       = aws_autoscaling_group.app_autoscaling_group.name
}

output "autoscaling_group_arn" {
  description = "Application Auto Scaling Group ARN"
  value       = aws_autoscaling_group.app_autoscaling_group.arn
}

output "cpu_scaling_policy_arn" {
  description = "CPU Target Tracking Scaling Policy ARN"
  value       = aws_autoscaling_policy.app_cpu_scaling_policy.arn
}
