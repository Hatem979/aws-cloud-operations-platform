output "alb_id" {
  description = "ID of the Application Load Balancer"
  value       = aws_lb.application_load_balancer.id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.application_load_balancer.arn
}

output "alb_arn_suffix" {
  description = "CloudWatch LoadBalancer dimension suffix"
  value       = aws_lb.application_load_balancer.arn_suffix
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.application_load_balancer.dns_name
}

output "alb_zone_id" {
  description = "Route 53 hosted zone ID of the ALB"
  value       = aws_lb.application_load_balancer.zone_id
}

output "target_group_arn" {
  description = "ARN of the application Target Group"
  value       = aws_lb_target_group.application_target_group.arn
}

output "target_group_arn_suffix" {
  description = "CloudWatch TargetGroup dimension suffix"
  value       = aws_lb_target_group.application_target_group.arn_suffix
}

output "target_group_name" {
  description = "Name of the application Target Group"
  value       = aws_lb_target_group.application_target_group.name
}

output "http_listener_arn" {
  description = "ARN of the HTTP Listener"
  value       = aws_lb_listener.http_listener.arn
}
