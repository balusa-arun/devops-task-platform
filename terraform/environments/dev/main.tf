locals {
  resource_prefix = "${var.project_name}-${var.environment}"
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_dynamodb_table" "tasks" {
  name = var.dynamodb_table_name
}


module "networking" {
  source = "../../modules/networking"

  project_name = var.project_name
  environment  = var.environment
}


module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.networking.vpc_id
}

module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
  environment  = var.environment
}

module "iam" {
  source = "../../modules/iam"

  project_name = var.project_name
  environment  = var.environment

  dynamodb_table_arn = data.aws_dynamodb_table.tasks.arn
}

module "ecs" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  execution_role_arn    = module.iam.ecs_execution_role_arn
  backend_task_role_arn = module.iam.backend_task_role_arn

  frontend_image = "${module.ecr.frontend_repository_url}:v2"
  backend_image  = "${module.ecr.backend_repository_url}:v2"

  dynamodb_table_name = var.dynamodb_table_name
  private_subnet_ids  = module.networking.private_subnet_ids

  frontend_security_group_id = module.security.frontend_security_group_id

  backend_security_group_id = module.security.backend_security_group_id

  frontend_target_group_arn = module.alb.frontend_target_group_arn

  backend_target_group_arn = module.alb.backend_target_group_arn

  depends_on = [
    module.vpc_endpoints
  ]
}


module "alb" {
  source = "../../modules/alb"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.networking.vpc_id

  public_subnet_ids = module.networking.public_subnet_ids

  alb_security_group_id = module.security.alb_security_group_id
}



module "vpc_endpoints" {
  source = "../../modules/vpc-endpoints"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  vpc_id = module.networking.vpc_id

  vpc_cidr = module.networking.vpc_cidr

  private_subnet_ids = module.networking.private_subnet_ids

  private_route_table_ids = module.networking.private_route_table_ids
}


module "monitoring" {
  source = "../../modules/monitoring"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  notification_email = var.notification_email

  ecs_cluster_name = module.ecs.cluster_name

  frontend_service_name = module.ecs.frontend_service_name

  backend_service_name = module.ecs.backend_service_name
  alb_arn_suffix       = module.alb.alb_arn_suffix

  frontend_target_group_arn_suffix = module.alb.frontend_target_group_arn_suffix

  backend_target_group_arn_suffix = module.alb.backend_target_group_arn_suffix
}