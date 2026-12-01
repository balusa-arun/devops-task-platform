resource "aws_sns_topic" "ecs_alerts" {
  name = "${var.project_name}-${var.environment}-ecs-alerts"

  tags = {
    Name = "${var.project_name}-${var.environment}-ecs-alerts"
  }
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.ecs_alerts.arn

  protocol = "email"

  endpoint = var.notification_email
}