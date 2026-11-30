output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "resource_prefix" {
  description = "Resource naming prefix"
  value       = local.resource_prefix
}

output "dynamodb_table_arn" {
  description = "Existing DynamoDB table ARN"
  value       = data.aws_dynamodb_table.tasks.arn
}