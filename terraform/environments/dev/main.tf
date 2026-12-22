data "aws_caller_identity" "current" {}

resource "aws_ssm_parameter" "application_release" {
  name  = "/cloud-operations-platform/${var.environment}/application/release"
  type  = "String"
  value = "artifacts/releases/v1.0.1/app.tar.gz"

  lifecycle {
    ignore_changes = [value]
  }

  tags = merge(local.common_tags, {
    Name      = "${var.project_name}-${var.environment}-application-release"
    Component = "Application"
  })
}

module "networking" {
  source = "../../modules/networking"

  project_name       = var.project_name
  environment        = var.environment
  availability_zones = ["us-east-1a", "us-east-1b"]

  vpc_cidr = "10.20.0.0/16"

  public_subnet_cidrs = [
    "10.20.0.0/24",
    "10.20.1.0/24"
  ]

  private_web_subnet_cidrs = [
    "10.20.10.0/24",
    "10.20.11.0/24"
  ]

  private_db_subnet_cidrs = [
    "10.20.20.0/24",
    "10.20.21.0/24"
  ]

  common_tags = local.common_tags
}

module "security" {
  source = "../../modules/security"

  project_name                      = var.project_name
  environment                       = var.environment
  vpc_id                            = module.networking.vpc_id
  application_release_parameter_arn = aws_ssm_parameter.application_release.arn

  common_tags = local.common_tags
}


module "compute" {

  source = "../../modules/compute"

  project_name = var.project_name
  environment  = var.environment

  private_subnet_ids = module.networking.private_web_subnet_ids

  app_security_group_id = module.security.app_security_group_id

  artifact_bucket_name       = module.s3.artifacts_bucket_name
  release_parameter_name     = aws_ssm_parameter.application_release.name
  db_secret_arn              = module.database.app_database_secret_arn
  cloudwatch_log_group_names = module.monitoring.log_group_names

  instance_profile_name = module.security.app_ec2_instance_profile_name
  instance_type         = var.instance_type

  min_size         = var.min_size
  desired_capacity = var.desired_capacity
  max_size         = var.max_size

  cpu_target_value = var.cpu_target_value

  common_tags = local.common_tags

  target_group_arns = [module.alb.target_group_arn]

  depends_on = [module.monitoring]
}

module "alb" {
  source = "../../modules/alb"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.networking.vpc_id

  public_subnet_ids = module.networking.public_subnet_ids

  alb_security_group_id = module.security.alb_security_group_id

  common_tags = local.common_tags
}

module "database" {
  source = "../../modules/database"

  project_name         = var.project_name
  environment          = var.environment
  private_subnet_ids   = module.networking.private_db_subnet_ids
  db_security_group_id = module.security.db_security_group_id
  app_ec2_role_name    = module.security.app_ec2_iam_role_name
  common_tags          = local.common_tags
}

module "s3" {
  source = "../../modules/s3"

  project_name = var.project_name
  environment  = var.environment

  bucket_name = "${var.project_name}-${var.environment}-artifacts"

  vpc_id = module.networking.vpc_id

  private_route_table_ids = module.networking.private_web_route_table_ids

  app_ec2_role_name = module.security.app_ec2_iam_role_name

  common_tags = local.common_tags
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_name   = var.project_name
  environment    = var.environment
  aws_region     = "us-east-1"
  dashboard_name = var.monitoring_dashboard_name
  alert_email    = var.alert_email

  app_ec2_role_name        = module.security.app_ec2_iam_role_name
  autoscaling_group_name   = "${var.project_name}-${var.environment}-app-asg"
  load_balancer_arn_suffix = module.alb.alb_arn_suffix
  target_group_arn_suffix  = module.alb.target_group_arn_suffix
  db_instance_identifier   = module.database.db_instance_id

  log_retention_days = var.log_retention_days

  ec2_cpu_threshold                = var.ec2_cpu_threshold
  memory_used_threshold            = var.memory_used_threshold
  disk_used_threshold              = var.disk_used_threshold
  minimum_healthy_targets          = var.minimum_healthy_targets
  target_5xx_threshold             = var.target_5xx_threshold
  alb_5xx_threshold                = var.alb_5xx_threshold
  rds_cpu_threshold                = var.rds_cpu_threshold
  rds_connections_threshold        = var.rds_connections_threshold
  rds_free_storage_threshold_bytes = var.rds_free_storage_threshold_bytes

  common_tags = local.common_tags
}


