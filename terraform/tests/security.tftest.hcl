mock_provider "aws" {}

variables {
  bucket_name       = "nexuscore-offline-reference"
  vpc_id            = "vpc-0123456789abcdef0"
  private_subnet_id = "subnet-0123456789abcdef0"
  ami_id            = "ami-0123456789abcdef0"
}

run "verify_private_reference" {
  command = plan

  assert {
    condition     = aws_s3_bucket_public_access_block.reference.block_public_acls && aws_s3_bucket_public_access_block.reference.block_public_policy && aws_s3_bucket_public_access_block.reference.ignore_public_acls && aws_s3_bucket_public_access_block.reference.restrict_public_buckets
    error_message = "All public access block settings must be enabled."
  }

  assert {
    condition     = aws_kms_key.reference.enable_key_rotation
    error_message = "KMS key rotation must be enabled."
  }

  assert {
    condition     = !aws_instance.reference.associate_public_ip_address && one(aws_instance.reference.root_block_device).encrypted
    error_message = "EC2 must be private and root volume encrypted."
  }

  assert {
    condition     = one(aws_instance.reference.metadata_options).http_tokens == "required"
    error_message = "IMDSv2 must be required."
  }

  assert {
    condition     = length(aws_security_group.reference.ingress) == 0 && length(aws_security_group.reference.egress) == 0
    error_message = "The reference security group must not permit traffic."
  }
}
