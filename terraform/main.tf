# main.tf

provider "aws" {
  region = var.aws_region
}

# Call the Networking Module
module "networking" {
  source = "./modules/networking"

  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  project_name         = var.project_name
}

module "storage" {
  source = "./modules/storage"

  project_name       = var.project_name
  # We get these values from the networking module outputs
  private_subnet_ids = module.networking.private_subnet_ids
  redis_sg_id        = module.networking.redis_sg_id
}

module "compute" {
  source = "./modules/compute"

  project_name      = var.project_name
  aws_region        = var.aws_region
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  app_sg_id         = module.networking.app_sg_id
  alb_sg_id         = module.networking.alb_sg_id
  
  # Pass data from Storage module
  redis_endpoint    = module.storage.redis_endpoint
  
  # Pass variable
  mongo_uri         = var.mongo_uri
}

module "monitoring" {
  source = "./modules/monitoring"

  project_name   = var.project_name
  asg_name       = module.compute.asg_name
  alb_arn_suffix = module.compute.alb_arn_suffix
}
