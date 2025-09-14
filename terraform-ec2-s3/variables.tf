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
