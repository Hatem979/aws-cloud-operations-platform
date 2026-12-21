output "artifacts_bucket_name" {
  description = "S3 bucket name for application artifacts"
  value       = aws_s3_bucket.application_artifacts_bucket.id
}

output "artifacts_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.application_artifacts_bucket.arn
}

output "s3_gateway_endpoint_id" {
  description = "S3 Gateway VPC Endpoint ID"
  value       = aws_vpc_endpoint.s3_gateway_endpoint.id
}

output "s3_gateway_endpoint_prefix_list_id" {
  description = "S3 managed prefix list ID"
  value       = aws_vpc_endpoint.s3_gateway_endpoint.prefix_list_id
}