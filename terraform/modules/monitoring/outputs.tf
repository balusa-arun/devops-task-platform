output "sns_topic_arn" {
  description = "SNS topic ARN for ECS monitoring"
  value       = aws_sns_topic.ecs_alerts.arn
}

output "dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.ecs_dashboard.dashboard_name
}