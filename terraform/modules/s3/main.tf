resource "aws_s3_bucket" "application_artifacts_bucket" {
  bucket = var.bucket_name

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-artifacts"
    Component = "S3"
    Purpose   = "Application Artifacts"
  })
}
resource "aws_s3_bucket_versioning" "application_artifacts_versioning" {
  bucket = aws_s3_bucket.application_artifacts_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "application_artifacts_encryption" {
  bucket = aws_s3_bucket.application_artifacts_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
resource "aws_s3_bucket_public_access_block" "application_artifacts_public_access" {
  bucket = aws_s3_bucket.application_artifacts_bucket.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_ownership_controls" "application_artifacts_ownership" {
  bucket = aws_s3_bucket.application_artifacts_bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_iam_role_policy" "app_s3_artifact_read_policy" {
  name = "${var.project_name}-${var.environment}-s3-artifact-read"
  role = var.app_ec2_role_name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowReadApplicationArtifacts"
        Effect = "Allow"
        Action = ["s3:GetObject"]
        Resource = [
          "${aws_s3_bucket.application_artifacts_bucket.arn}/artifacts/releases/*"
        ]
      }
    ]
  })
}

resource "aws_vpc_endpoint" "s3_gateway_endpoint" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.us-east-1.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = var.private_route_table_ids

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "AllowReadApplicationArtifacts"
        Effect    = "Allow"
        Principal = "*"

        Action = ["s3:GetObject"]
        Resource = [
          "${aws_s3_bucket.application_artifacts_bucket.arn}/artifacts/releases/*"
        ]
      },
      {
        Sid       = "AllowAmazonLinux2023RepositoryAccess"
        Effect    = "Allow"
        Principal = "*"

        Action = ["s3:GetObject"]
        Resource = [
          "arn:aws:s3:::al2023-repos-us-east-1-de612dc2/core/*",
          "arn:aws:s3:::al2023-repos-us-east-1-de612dc2/kernel-livepatch/*",
          "arn:aws:s3:::al2023-repos-us-east-1-de612dc2/blobstore/*"
        ]
      }
    ]
  })


  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-s3-gateway-endpoint"
    Component = "Networking"
  })
}
