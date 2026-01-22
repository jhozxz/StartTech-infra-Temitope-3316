output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "ecr_repo_url" {
  value = aws_ecr_repository.backend_repo.repository_url
}

output "asg_name" {
  value = aws_autoscaling_group.bar.name
}

# Added for Monitoring
output "alb_arn_suffix" {
  value = aws_lb.main.arn_suffix
}
