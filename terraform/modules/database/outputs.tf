output "db_instance_id" {
  description = "RDS DB instance identifier"
  value       = aws_db_instance.mysql_database.identifier
}

output "db_endpoint" {
  description = "RDS database endpoint"
  value       = aws_db_instance.mysql_database.address
}

output "db_port" {
  description = "RDS database port"
  value       = aws_db_instance.mysql_database.port
}

output "db_name" {
  description = "Initial database name"
  value       = aws_db_instance.mysql_database.db_name
}

output "db_master_user_secret_arn" {
  description = "ARN of the managed master user secret"
  value       = aws_db_instance.mysql_database.master_user_secret[0].secret_arn
}

output "app_database_secret_arn" {
  description = "ARN of the application database credentials secret"

  value = aws_secretsmanager_secret.app_database_secret.arn
}
