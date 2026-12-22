# Application EC2 IAM Role

resource "aws_iam_role" "app_ec2_iam_role" {
  name = "${var.project_name}-${var.environment}-app-ec2-role"

  description = "IAM role for Application EC2 instances managed by SSM"

  # Trust Relationship

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-app-ec2-role"
    Component = "Application"
    Purpose   = "EC2-SSM-Management"
  })
}

# Attach SSM Managed Policy to Application EC2 Role

resource "aws_iam_role_policy_attachment" "app_ec2_ssm_policy_attachment" {
  role = aws_iam_role.app_ec2_iam_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "app_release_parameter_read" {
  name = "${var.project_name}-${var.environment}-app-release-parameter-read"
  role = aws_iam_role.app_ec2_iam_role.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ReadApplicationReleaseParameter"
        Effect   = "Allow"
        Action   = ["ssm:GetParameter"]
        Resource = var.application_release_parameter_arn
      }
    ]
  })
}

# Application EC2 Instance Profile

resource "aws_iam_instance_profile" "app_ec2_instance_profile" {
  name = "${var.project_name}-${var.environment}-app-ec2-profile"

  role = aws_iam_role.app_ec2_iam_role.name

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-app-ec2-profile"
    Component = "Application"
    Purpose   = "EC2-SSM-Management"
  })
}
