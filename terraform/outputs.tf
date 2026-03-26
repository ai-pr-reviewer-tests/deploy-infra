output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
}

output "s3_bucket_name" {
  description = "S3 data bucket name"
  value       = aws_s3_bucket.data.id
}

output "receipts_bucket_name" {
  description = "S3 receipts bucket name"
  value       = aws_s3_bucket.receipts.id
}

output "receipts_bucket_arn" {
  description = "S3 receipts bucket ARN"
  value       = aws_s3_bucket.receipts.arn
}

output "receipts_kms_key_arn" {
  description = "KMS key ARN for receipt encryption"
  value       = aws_kms_key.receipts.arn
}
