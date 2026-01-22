# variables.tf

variable "aws_region" {
  description = "AWS region to deploy to"
  default     = "us-east-1"
}

variable "project_name" {
  default = "starttech-temitope"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  default = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "availability_zones" {
  default = ["us-east-1a", "us-east-1b"]
}

variable "mongo_uri" {
  description = "MongoDB Connection String"
  type        = string
  sensitive   = true
  default     = "mongodb+srv://dummy:user@cluster.mongodb.net/test" # Placeholder
}
