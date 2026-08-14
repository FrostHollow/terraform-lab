# Dzien 2: Spleciona konfiguracja SOC (workspaces)

terraform {
  required_version = ">= 1.0" #Nowosc: minimalna wersja Terraforma

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region                      = "eu-central-1"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  access_key                  = "mock"
  secret_key                  = "mock"
}

# ------- ZMIENNE -------
variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "enable_logging" {
  type    = bool # Nowosc: typ bool (true/false)
  default = false
}

variable "enable_monitoring" {
  type    = bool
  default = false
}

variable "enable_backup" {
  type    = bool
  default = false
}

variable "enable_alerting" {
  type    = bool
  default = false
}

# -------- ZASOBY ----------
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Bucket z nazwa zalezna od workspace!
resource "aws_s3_bucket" "soc_logs" {
  bucket = "soc-${terraform.workspace}-logs-${random_id.bucket_suffix.hex}"

  tags = {
    Environment = terraform.workspace
    Purpose     = "SOC Logs"
    ManagedBy   = "Terraform"
  }
}

# Nowosc: count + ternary -> bucket istnieje tylko gdy enable_backup = true
resource "aws_s3_bucket" "soc_backup" {
  count  = var.enable_backup ? 1 : 0
  bucket = "soc-${terraform.workspace}-backup-${random_id.bucket_suffix.hex}"

  tags = {
    Environment = terraform.workspace
    Purpose     = "SOC Backup"
  }
}

resource "aws_security_group" "kali_sg" {
  name        = "kali-soc-sg-${terraform.workspace}"
  description = "Security group for Kali in ${terraform.workspace}"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Environment = terraform.workspace
  }
}

resource "aws_instance" "kali_soc" {
  ami                    = "ami-placeholder"
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.kali_sg.id]

  tags = {
    Name        = "kali-soc-${terraform.workspace}"
    Environment = terraform.workspace
  }
}

# Local provider: raport srodowiska na dysku
resource "local_file" "env_report" {
  filename = "${path.module}/reports/${terraform.workspace}.txt"
  content  = <<-EOT
Environment : ${terraform.workspace}
Instance : ${var.instance_type}
Logging : ${var.enable_logging}
Monitoring : ${var.enable_monitoring}
Backup : ${var.enable_backup}
Alerting : ${var.enable_alerting}
EOT
}

# ------- OUTPUTY --------
output "environment" {
  value = terraform.workspace
}

output "bucket_name" {
  value = aws_s3_bucket.soc_logs.bucket
}

output "instance_type" {
  value = var.instance_type
}


