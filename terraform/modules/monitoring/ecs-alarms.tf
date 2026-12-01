locals {
  ecs_services = {
    frontend = var.frontend_service_name
    backend  = var.backend_service_name
  }

  ecs_metrics = {
    cpu    = "CPUUtilization"
    memory = "MemoryUtilization"
  }

  ecs_alarms = {
    for pair in setproduct(
      keys(local.ecs_services),
      keys(local.ecs_metrics)
    ) :
    "${pair[0]}-${pair[1]}" => {
      service_name = local.ecs_services[pair[0]]
      metric_name  = local.ecs_metrics[pair[1]]
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_utilization" {
  for_each = local.ecs_alarms

  alarm_name = "${var.project_name}-${var.environment}-${each.key}-high"

  alarm_description = "High ECS utilization for ${each.value.service_name}"

  comparison_operator = "GreaterThanOrEqualToThreshold"

  evaluation_periods  = 2
  datapoints_to_alarm = 2

  metric_name = each.value.metric_name
  namespace   = "AWS/ECS"

  period    = 300
  statistic = "Average"

  threshold = 80

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = each.value.service_name
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [
    aws_sns_topic.ecs_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.ecs_alerts.arn
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-high"
  }
}