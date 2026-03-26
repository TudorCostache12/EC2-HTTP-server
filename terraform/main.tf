# Configure Terraform settings and specify required AWS provider version
terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 5.0"
        }
    }
}

# Configure AWS provider to use the eu-central-1 region
provider "aws" {
  region = "eu-central-1"
}

# Create an EC2 instance with SSH access capabilities
# Uses a t3.micro instance type
# Associates the SSH key pair and security group for remote access
resource "aws_instance" "ec2_instance" {
  ami           = "ami-01f79b1e4a5c64257"
  instance_type = "t3.micro"

  key_name = aws_key_pair.key_pair.key_name
  vpc_security_group_ids = [aws_security_group.ssh_sg.id]

  tags = {
    Name = "TerraformEC2Instance"
  }
  
}

# Create a security group that allows SSH access (port 22) from any IP address
# Configured for the specified VPC to control inbound and outbound traffic
resource "aws_security_group" "ssh_sg" {
  name = "terraform_ssh_security_group"
  description = "Allow SSH inbound traffic"
  vpc_id = "vpc-081a40a9154b42ff4"

  ingress {
    description = "private access to EC2 instance via SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.ssh_access_ip}"]
  }

  ingress {
    description = "Allow HTTP traffic from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform_ssh_security_group"
  }
}

resource "local_file" "ansible_inventory" {
  filename = "../ansible/inventory.ini"
  content = <<EOT
[ec2]
ec2_instance ansible_host=${aws_instance.ec2_instance.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa
EOT
}

# Create an AWS key pair for EC2 SSH access using the local public key
# This enables secure remote access to the EC2 instance
resource "aws_key_pair" "key_pair" {
  key_name   = "terraform_key_pair"
  public_key = file("~/.ssh/id_rsa.pub")
}

# Output the public IP address of the EC2 instance for easy access
output "ec2_public_ip" {
    value = aws_instance.ec2_instance.public_ip
}