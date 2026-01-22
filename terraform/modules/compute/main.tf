# modules/compute/main.tf

# --- 1. ECR REPOSITORY (Docker Image Storage) ---
resource "aws_ecr_repository" "backend_repo" {
  name                 = "${var.project_name}-backend"
  image_tag_mutability = "MUTABLE"
  force_delete         = true # Allows deleting repo even if it has images

  image_scanning_configuration {
    scan_on_push = true
  }
}

# --- 2. IAM ROLE (Permissions for EC2) ---
# Create a role that EC2 instances will assume
resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

# Attach policy to allow pulling images from ECR
resource "aws_iam_role_policy_attachment" "ecr_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Attach policy to allow sending logs to CloudWatch
resource "aws_iam_role_policy_attachment" "cloudwatch_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Create Instance Profile (This is what we actually attach to the EC2)
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

# --- 3. LOAD BALANCER (ALB) ---
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids
}

resource "aws_lb_target_group" "main" {
  name     = "${var.project_name}-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"  # We will create this endpoint in Go later
    healthy_threshold   = 2
    unhealthy_threshold = 10
  }
}

resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

# --- 4. LAUNCH TEMPLATE (Server Blueprint) ---
resource "aws_launch_template" "app_launch_template" {
  name_prefix   = "${var.project_name}-template"
  image_id      = "ami-0e2c8caa4b6378d8c" # Ubuntu 24.04 LTS in us-east-1 (Check region if different!)
  instance_type = "t3.micro"

  network_interfaces {
    security_groups = [var.app_sg_id]
    associate_public_ip_address = true # Needed if no NAT Gateway exists
  }

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  # This script runs when the server turns on
  user_data = base64encode(<<-EOF
              #!/bin/bash
              # Install Docker
              apt-get update
              apt-get install -y docker.io awscli
              systemctl start docker
              systemctl enable docker
              
              # Add ubuntu user to docker group
              usermod -aG docker ubuntu

              # Login to ECR
              aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.backend_repo.repository_url}

              # Pull and Run Container (Will fail initially until we push an image)
              docker pull ${aws_ecr_repository.backend_repo.repository_url}:latest
              docker run -d -p 8080:8080 \
                -e MONGO_URI='${var.mongo_uri}' \
                -e REDIS_HOST='${var.redis_endpoint}' \
                ${aws_ecr_repository.backend_repo.repository_url}:latest
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-backend"
    }
  }
}

# --- 5. AUTO SCALING GROUP (ASG) ---
resource "aws_autoscaling_group" "bar" {
  name                = "${var.project_name}-asg"
  desired_capacity    = 1
  max_size            = 2
  min_size            = 1
  vpc_zone_identifier = var.public_subnet_ids # Using Public subnets to avoid NAT Gateway costs
  target_group_arns   = [aws_lb_target_group.main.arn]

  launch_template {
    id      = aws_launch_template.app_launch_template.id
    version = "$Latest"
  }
  
  # Refresh instances when Launch Template changes (Zero Downtime Deployment)
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
  }
}
