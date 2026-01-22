output "load_balancer_url" {
  value = "http://${module.compute.alb_dns_name}"
}

output "ecr_repo_url" {
  value = module.compute.ecr_repo_url
}
