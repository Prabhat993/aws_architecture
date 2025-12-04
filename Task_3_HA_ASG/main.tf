provider "aws" { 
  region = "us-east-1" 
}

# --- VPC Setup (Reused logic) ---
resource "aws_default_vpc" "default" {} # Using Default VPC for simplicity
resource "aws_default_subnet" "default_az1" { availability_zone = "us-east-1a" }
resource "aws_default_subnet" "default_az2" { availability_zone = "us-east-1b" }

# --- Security Group ---
resource "aws_security_group" "lb_sg" {
  name = "Prabhat_Kumar_Pal_ALB_SG"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress { 
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"] 
  }
}

# --- Load Balancer ---
resource "aws_lb" "app_lb" {
  name               = "Prabhat-Kumar-Pal-ALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = [
    aws_default_subnet.default_az1.id, 
    aws_default_subnet.default_az2.id
  ]
}

resource "aws_lb_target_group" "tg" {
  name     = "Prabhat-Kumar-Pal-TG"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_default_vpc.default.id
}

resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.app_lb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# --- Auto Scaling ---
resource "aws_launch_template" "foobar" {
  name_prefix   = "Prabhat_Kumar_Pal_LT"
  image_id      = "ami-0c614dee691cbbf37"
  instance_type = "t3.micro" # unchanged as requested
  
  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.lb_sg.id]
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum install -y nginx
              systemctl start nginx
              echo "<h1>High Availability Demo</h1>" > /usr/share/nginx/html/index.html
              EOF
  )
}

resource "aws_autoscaling_group" "bar" {
  desired_capacity    = 2
  max_size            = 3
  min_size            = 1
  vpc_zone_identifier = [
    aws_default_subnet.default_az1.id,
    aws_default_subnet.default_az2.id
  ]

  target_group_arns = [aws_lb_target_group.tg.arn]

  launch_template {
    id      = aws_launch_template.foobar.id
    version = "$Latest"
  }
}
