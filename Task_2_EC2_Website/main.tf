provider "aws" {
  region = "us-east-1"
}

# Security Group
resource "aws_security_group" "web_sg" {
  name        = "Prabhat_Kumar_Pal_Web_SG"
  description = "Allow HTTP and SSH"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Web accessible to world
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Best practice: Replace 0.0.0.0/0 with your actual IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami           = "ami-0c614dee691cbbf37" # Amazon Linux 2 AMI ID
  instance_type = "t3.micro"              # Updated as per your request
  security_groups = [aws_security_group.web_sg.name]
  
  tags = { 
    Name = "Prabhat_Kumar_Pal_Resume_Site" 
  }

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "<h1>Resume of Prabhat Kumar Pal</h1><p>Experience: AWS Cloud Engineer</p>" > /usr/share/nginx/html/index.html
              EOF
}

output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}
