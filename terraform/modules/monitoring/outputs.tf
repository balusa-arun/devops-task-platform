output "sns_topic_arn" {
  description = "SNS topic ARN for ECS monitoring"
  value       = aws_sns_topic.ecs_alerts.arn
}