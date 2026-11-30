locals {
  resource_prefix = "${var.project_name}-${var.environment}"
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_dynamodb_table" "tasks" {
  name = var.dynamodb_table_name
}