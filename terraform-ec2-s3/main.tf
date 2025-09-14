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
    Name = "TerraformAssignment"
  }
}

# EC2 instance
resource "aws_instance" "assignment_ec2" {
  ami           = data.aws_ami.amzn2.id
  instance_type = var.ec2_instance_type

  # Uses default VPC and default security group unless you specify others
  tags = {
    Name = "TerraformAssignment"
  }
}
