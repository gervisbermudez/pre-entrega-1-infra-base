terraform {
  backend "s3" {
    bucket         = "pulso-tfstate-dev"
    key            = "dev/plataforma/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "pulso-tfstate-lock" # mismo nombre que bootstrap/aws_dynamodb_table.lock

    # --- Solo para LocalStack: en AWS real se borran estas líneas ---
    access_key                  = "test"
    secret_key                  = "test"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    use_path_style              = true
    endpoints = {
      s3       = "http://localhost:4566"
      dynamodb = "http://localhost:4566"
    }
  }
}
