variable "project_name" {
  type    = string
  default = "devops-task-platform"

}

variable "environment" {
  type    = string
  default = "test"

}

variable "dynamodb_table_name" {
  type    = string
  default = "devops-task-platform-dev"

}

variable "notification_email" {
  type    = string
  default = "arun.balusa@gmail.com"

}
variable "aws_region" {
  type    = string
  default = "ap-south-1"
}
