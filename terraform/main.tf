# Offline reference configuration. Do not apply; CI does not have AWS credentials.
terraform {
  required_version = "~> 1.9.8"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 5.100.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
}

variable "bucket_name" {
  type        = string
  description = "Unique name for the hypothetical private lab bucket."
}

variable "vpc_id" {
  type        = string
  description = "Existing hypothetical VPC ID."
}

variable "private_subnet_id" {
  type        = string
  description = "Existing hypothetical private subnet ID."
}

variable "ami_id" {
  type        = string
  description = "Approved hypothetical AMI ID."
}

resource "aws_s3_bucket" "reference" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_public_access_block" "reference" {
  bucket                  = aws_s3_bucket.reference.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "reference" {
  bucket = aws_s3_bucket.reference.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "reference" {
  bucket = aws_s3_bucket.reference.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_kms_key" "reference" {
  description             = "Encryption key for offline lab reference"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_s3_bucket_server_side_encryption_configuration" "reference" {
  bucket = aws_s3_bucket.reference.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.reference.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_security_group" "reference" {
  name_prefix = "nexuscore-private-"
  description = "No inbound or outbound access for the offline lab"
  vpc_id      = var.vpc_id
  ingress     = []
  egress      = []
}

resource "aws_instance" "reference" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [aws_security_group.reference.id]
  associate_public_ip_address = false

  root_block_device {
    encrypted = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
}
