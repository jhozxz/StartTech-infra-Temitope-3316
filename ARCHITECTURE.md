# System Architecture

## High-Level Design
The system follows a standard 3-tier web architecture deployed on AWS.

### 1. Networking (VPC)
* **VPC:** Custom VPC with 2 Public and 2 Private subnets across 2 Availability Zones.
* **Security:**
  - `alb_sg`: Open to world (80/443).
  - `app_sg`: Only allows traffic from `alb_sg`.

### 2. Compute & Scaling
* **EC2:** T2.micro instances running Ubuntu.
* **ASG:** Auto Scaling Group configured to scale based on CPU utilization.
* **Load Balancer:** Application Load Balancer (ALB) distributes traffic and performs health checks (`/health`).

### 3. CI/CD Pipelines
* **Frontend:** Builds React bundle -> Syncs to S3.
* **Backend:** Runs Tests -> Builds Docker Image -> Pushes to ECR -> Triggers Instance Refresh.
