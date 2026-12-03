module "vpc" {
  source               = "../../modules/networking"
  vpc_cidr             = "192.168.0.0/16"
  project_name         = var.project_name
  environment          = var.environment
  public_subnet_cidrs  = ["192.168.1.0/24", "192.168.2.0/24"]
  private_subnet_cidrs = ["192.168.4.0/24", "192.168.5.0/24"]

}

module "test_securtity_groups" {
  source       = "../../modules/security"
  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
}
