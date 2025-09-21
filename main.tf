
terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.5"
    }
  }
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "bucket_prefix" {
  description = "Prefix for the S3 bucket name (must be DNS-safe, no uppercase)"
  type        = string
  default     = "terraform-assignment-1119"
}


provider "aws" {
  region  = var.aws_region
  profile = "jubaer-ostad"
}


# Get a recent Amazon Linux 2 AMI (x86_64, HVM)
data "aws_ami" "amzn2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Random suffix to ensure the S3 bucket name is globally unique
resource "random_string" "bucket_suffix" {
  length  = 6
  upper   = false
  special = false
}

# S3 bucket
resource "aws_s3_bucket" "assignment_bucket" {
  bucket = "${var.bucket_prefix}-${random_string.bucket_suffix.result}"

  tags = {
    Name = "TerraformAssignment-jubaer"
  }
}

# Get the default VPC
data "aws_vpc" "default" {
  default = true
}

# Get all subnets in the default VPC
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}


# EC2 instance
resource "aws_instance" "assignment_ec2" {
  ami           = data.aws_ami.amzn2.id
  instance_type = var.ec2_instance_type

  # Pick the first subnet from the default VPC
  subnet_id = data.aws_subnets.default.ids[0]

  # Uses default VPC and default security group unless you specify others
  tags = {
    Name = "TerraformAssignment-jubaer"
  }
}


output "bucket_name" {
  value       = aws_s3_bucket.assignment_bucket.bucket
  description = "Name of the S3 bucket"
}

output "ec2_instance_id" {
  value       = aws_instance.assignment_ec2.id
  description = "ID of the EC2 instance"
}

output "ec2_public_ip" {
  value       = aws_instance.assignment_ec2.public_ip
  description = "Public IP of the EC2 instance (if assigned)"
}
