# Application Auto Scaling Group

resource "aws_autoscaling_group" "app_autoscaling_group" {

  name = "${var.project_name}-${var.environment}-app-asg"

  min_size         = var.min_size
  desired_capacity = var.desired_capacity
  max_size         = var.max_size

  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id = aws_launch_template.app_launch_template.id

    version = aws_launch_template.app_launch_template.latest_version
  }

  target_group_arns = var.target_group_arns

  health_check_type = length(var.target_group_arns) > 0 ? "ELB" : "EC2"

  health_check_grace_period = 300

  default_cooldown = 300

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 100
      max_healthy_percentage = 200
      instance_warmup        = 600
    }

  }

  dynamic "tag" {
    for_each = merge(var.common_tags, {
      Name      = "${var.project_name}-${var.environment}-app-asg-instance"
      Component = "Application"
      Tier      = "Private"
    })

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    ignore_changes = [
      desired_capacity
    ]
  }
}

# CPU Target Tracking Scaling Policy

resource "aws_autoscaling_policy" "app_cpu_scaling_policy" {

  name = "${var.project_name}-${var.environment}-app-cpu-scaling"

  autoscaling_group_name = aws_autoscaling_group.app_autoscaling_group.name

  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {

    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = var.cpu_target_value

  }
}
