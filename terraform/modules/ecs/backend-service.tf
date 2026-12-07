resource "aws_ecs_service" "backend" {
  name = "${var.project_name}-${var.environment}-backend-service"

  cluster = aws_ecs_cluster.main.id

  task_definition = aws_ecs_task_definition.backend.arn

  desired_count = 1

  launch_type = "FARGATE"

  platform_version = "LATEST"

  network_configuration {
    subnets = var.private_subnet_ids

    security_groups = [
      var.backend_security_group_id
    ]

    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.backend_target_group_arn

    container_name = "backend"

    container_port = 8000
  }

  health_check_grace_period_seconds = 60

  deployment_minimum_healthy_percent = 100

  deployment_maximum_percent = 200

  enable_execute_command = false

  tags = {
    Name = "${var.project_name}-${var.environment}-backend-service"
  }

  # deployment_circuit_breaker {
  # enable   = true
  # rollback = true
  # }

  # lifecycle {
  #   ignore_changes = [
  #     task_definition
  #   ]
  # }
}

