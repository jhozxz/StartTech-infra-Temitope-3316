# StartTech DevOps Assessment - Temitope

## Overview
This project implements a complete CI/CD pipeline for a Full-Stack Application (React + Golang) on AWS using Terraform for Infrastructure as Code.

## Repositories
1. **Infrastructure:** [LINK_TO_THIS_REPO]
2. **Application:** [LINK_TO_APP_REPO]

## Architecture
* **Frontend:** React App hosted on S3.
* **Backend:** Golang API on EC2 (Auto Scaling Group) behind an Application Load Balancer.
* **Database:** MongoDB Atlas (Persistence).
* **Observability:** CloudWatch Logs and Dashboards.

## How to Deploy
1. **Infrastructure:** - Clone the infra repo.
   - Run `terraform init` and `terraform apply` in the `terraform/` directory.
2. **Application:** - Push to `main` branch to trigger GitHub Actions.
   - Pipelines build Docker images and update the ASG.
