variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "devops-task-platform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "dynamodb_table_name" {
  description = "Existing DynamoDB table"
  type        = string
  default     = "devops-task-platform-dev"
}

variable "notification_email" {
  description = "Email address for monitoring notifications"
  type        = string
  default = "arun.balusa@gmail.com"
}