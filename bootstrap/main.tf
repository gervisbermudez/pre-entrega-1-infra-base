# Bootstrap: crea el bucket que va a guardar el state remoto.
# Este proyecto usa state LOCAL a propósito (el huevo y la gallina:
# no podés guardar el state en un bucket que todavía no existe).
terraform {
  required_version = ">= 1.11"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}

provider "aws" {
  region                      = var.region
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true
  endpoints {
    s3       = var.endpoint
    sts      = var.endpoint
    dynamodb = var.endpoint
  }
}

variable "region" {
  description = "Región AWS emulada por LocalStack"
  type        = string
  default     = "us-east-1"
}

variable "endpoint" {
  description = "Endpoint de LocalStack"
  type        = string
  default     = "http://localhost:4566"
}

variable "state_bucket" {
  description = "Bucket S3 que guarda el state remoto del entorno dev"
  type        = string
  default     = "pulso-tfstate-dev"
}

variable "lock_table" {
  description = "Tabla DynamoDB para el lock del state. Tiene que coincidir con dynamodb_table del backend."
  type        = string
  default     = "pulso-tfstate-lock"
}

resource "aws_s3_bucket" "state" {
  bucket = var.state_bucket
  lifecycle {
    prevent_destroy = true # el state es el activo más valioso del proyecto
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lock de Terraform. El backend de environments/dev apunta a este nombre
# (no se puede interpolar: el bloque backend no acepta variables).
resource "aws_dynamodb_table" "lock" {
  name         = var.lock_table
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name      = var.lock_table
    Project   = "pulso-plataforma-datos"
    ManagedBy = "terraform"
  }
}

output "state_bucket" {
  description = "Bucket S3 del state remoto"
  value       = aws_s3_bucket.state.bucket
}

output "lock_table" {
  description = "Tabla DynamoDB de locking del state"
  value       = aws_dynamodb_table.lock.name
}
