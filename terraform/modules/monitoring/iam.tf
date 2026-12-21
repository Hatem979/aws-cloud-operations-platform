resource "aws_iam_role_policy" "cloudwatch_agent" {
  name = "${var.project_name}-${var.environment}-cloudwatch-agent"
  role = var.app_ec2_role_name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "PublishCWAgentMetrics"
        Effect   = "Allow"
        Action   = ["cloudwatch:PutMetricData"]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "CWAgent"
          }
        }
      },
      {
        Sid    = "WriteApplicationLogStreams"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = [
          for log_group in aws_cloudwatch_log_group.application : "${log_group.arn}:log-stream:*"
        ]
      },
      {
        Sid    = "DescribeApplicationLogStreams"
        Effect = "Allow"
        Action = ["logs:DescribeLogStreams"]
        Resource = [
          for log_group in aws_cloudwatch_log_group.application : log_group.arn
        ]
      },
      {
        Sid      = "DiscoverConfiguredLogGroups"
        Effect   = "Allow"
        Action   = ["logs:DescribeLogGroups"]
        Resource = "*"
      },
      {
        Sid      = "ReadInstanceTagsForMetricDimensions"
        Effect   = "Allow"
        Action   = ["ec2:DescribeTags"]
        Resource = "*"
      }
    ]
  })
}
