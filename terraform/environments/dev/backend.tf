terraform {
  backend "s3" {
    bucket       = "devops-task-platform-tfstate-400714277542"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}