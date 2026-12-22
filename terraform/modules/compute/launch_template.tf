# Application EC2 Launch Template

resource "aws_launch_template" "app_launch_template" {

  name = "${var.project_name}-${var.environment}-app-lt"

  description = "Launch Template for Application EC2 instances"

  image_id = data.aws_ssm_parameter.amazon_linux_2023_ami.value

  instance_type = var.instance_type

  vpc_security_group_ids = [
    var.app_security_group_id
  ]

  iam_instance_profile {
    name = var.instance_profile_name
  }

  # No SSH Key Pair

  # IMDSv2 Security

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # EBS Volume Configuration

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  user_data = base64encode(
    templatefile("${path.module}/user_data.sh", {
      artifact_bucket_name   = var.artifact_bucket_name
      release_parameter_name = var.release_parameter_name
      aws_region             = "us-east-1"
      db_secret_arn          = var.db_secret_arn
      log_group_names        = var.cloudwatch_log_group_names
    })
  )
  tag_specifications {
    resource_type = "instance"

    tags = merge(var.common_tags, {
      Name      = "${var.project_name}-${var.environment}-app-ec2"
      Component = "Application"
      Tier      = "Private"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.common_tags, {
      Name      = "${var.project_name}-${var.environment}-app-ebs"
      Component = "Application"
    })
  }

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-app-lt"
    Component = "Application"
  })

  update_default_version = true
}
