variable "project_name" { type = string }
variable "aws_region" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "app_sg_id" { type = string }
variable "alb_sg_id" { type = string }
variable "mongo_uri" { type = string }
variable "redis_endpoint" { type = string }
