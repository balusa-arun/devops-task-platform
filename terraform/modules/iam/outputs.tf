output "ecs_execution_role_arn" {
  description = "ECS task execution role ARN"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "backend_task_role_arn" {
  description = "Backend ECS task role ARN"
  value       = aws_iam_role.ecs_backend_task_role.arn
}