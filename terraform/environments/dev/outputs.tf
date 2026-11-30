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

output "ecs_execution_role_arn" {
  description = "ECS execution role ARN"
  value       = module.iam.ecs_execution_role_arn
}

output "backend_task_role_arn" {
  description = "Backend task role ARN"
  value       = module.iam.backend_task_role_arn
}