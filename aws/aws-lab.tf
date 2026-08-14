terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region                      = "eu-central-1"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  access_key = "mock"
  secret_key = "mock"
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "environment" {
  type    = string
  default = "lab"
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "soc_logs" {
  bucket = "soc-lab-logs-${var.environment}-${random_id.bucket_suffix.hex}"

  tags = {
    Environment = var.environment
    Purpose     = "SOC Logs"
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "kali_sg" {
  name        = "kali-soc-sg"
  description = "Security group for Kali Linux SOC instance"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
  }

  tags = {
    Name        = "kali-soc-sg"
    Environment = var.environment
  }
}

resource "aws_instance" "kali_soc" {
  ami                    = "ami-placeholder"
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.kali_sg.id]

  tags = {
    Name        = "Kali-SOC-Analyzer"
    Environment = var.environment
  }
}

output "kali_public_ip" {
  value       = aws_instance.kali_soc.public_ip
  description = "Public IP od Kali Linux instance"
}

output "s3_bucket_name" {
  value       = aws_s3_bucket.soc_logs.bucket
  description = "Name of the SOC logs S3 buckt"
}
