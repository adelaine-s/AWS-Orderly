terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 6.0"
        }
    }
}

provider "aws" {
  region = var.region

  # Floci-only workarounds: switched off when talking to real AWS
  skip_credentials_validation = var.aws_endpoint != ""
  skip_metadata_api_check     = var.aws_endpoint != ""
  skip_requesting_account_id  = var.aws_endpoint != ""
  s3_use_path_style           = var.aws_endpoint != ""

  # Empty aws_endpoint = real AWS
  endpoints {
    dynamodb       = var.aws_endpoint
    secretsmanager = var.aws_endpoint
    lambda         = var.aws_endpoint
    apigateway     = var.aws_endpoint
    apigatewayv2   = var.aws_endpoint
    ecr            = var.aws_endpoint
    iam            = var.aws_endpoint
    sts            = var.aws_endpoint
    sqs            = var.aws_endpoint
    sns            = var.aws_endpoint
    s3             = var.aws_endpoint
  }
}
