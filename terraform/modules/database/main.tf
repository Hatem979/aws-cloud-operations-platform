# RDS DB Subnet Group

resource "aws_db_subnet_group" "database_subnet_group" {
  name = "${var.project_name}-${var.environment}-db-subnet-group"

  description = "Private subnet group for RDS MySQL"

  subnet_ids = var.private_subnet_ids

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-db-subnet-group"
    Component = "Database"
    Tier      = "Private"
  })
}


# RDS MySQL Instance

resource "aws_db_instance" "mysql_database" {
  identifier = "${var.project_name}-${var.environment}-mysql"

  engine         = "mysql"
  engine_version = "8.4"

  instance_class = var.db_instance_class

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.database_subnet_group.name
  vpc_security_group_ids = [var.db_security_group_id]

  publicly_accessible = false
  port                = 3306

  multi_az = false

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"

  maintenance_window = "Mon:04:00-Mon:05:00"

  auto_minor_version_upgrade = true

  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.project_name}-${var.environment}-mysql-final"

  enabled_cloudwatch_logs_exports = [
    "error",
    "general",
    "slowquery"
  ]

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-mysql"
    Component = "Database"
    Tier      = "Private"
  })
}


# Application Database Credentials Secret

resource "aws_secretsmanager_secret" "app_database_secret" {
  name = "${var.project_name}/${var.environment}/database/application"

  description = "Database credentials for the application"

  recovery_window_in_days = 7

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-app-db-secret"
    Component = "Database"
    Tier      = "Private"
  })
}


# Allow Application EC2 to Read Application Secret

resource "aws_iam_role_policy" "app_database_secret_policy" {
  name = "${var.project_name}-${var.environment}-app-db-secret-policy"

  role = var.app_ec2_role_name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = aws_secretsmanager_secret.app_database_secret.arn
      }
    ]
  })
}
