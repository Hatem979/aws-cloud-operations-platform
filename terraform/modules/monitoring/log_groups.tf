locals {
  application_log_groups = {
    gunicorn_access = "/${var.project_name}/${var.environment}/app/gunicorn-access"
    gunicorn_error  = "/${var.project_name}/${var.environment}/app/gunicorn-error"
    application     = "/${var.project_name}/${var.environment}/app/application"
    system          = "/${var.project_name}/${var.environment}/system/messages"
  }
}

resource "aws_cloudwatch_log_group" "application" {
  for_each = local.application_log_groups

  name              = each.value
  retention_in_days = var.log_retention_days

  tags = merge(var.common_tags, {
    Name      = each.value
    Component = "Application"
  })
}
