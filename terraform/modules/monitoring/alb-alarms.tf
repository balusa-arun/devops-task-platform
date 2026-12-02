locals {
  alb_target_groups = {
    frontend = var.frontend_target_group_arn_suffix
    backend  = var.backend_target_group_arn_suffix
  }
}

resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_targets" {
  for_each = local.alb_target_groups

  alarm_name = "${var.project_name}-${var.environment}-${each.key}-unhealthy-targets"

  alarm_description = "Unhealthy ALB targets for ${each.key}"

  comparison_operator = "GreaterThanOrEqualToThreshold"

  evaluation_periods  = 2
  datapoints_to_alarm = 2

  metric_name = "UnHealthyHostCount"
  namespace   = "AWS/ApplicationELB"

  period    = 60
  statistic = "Minimum"

  threshold = 1

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = each.value
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [
    aws_sns_topic.ecs_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.ecs_alerts.arn
  ]
}