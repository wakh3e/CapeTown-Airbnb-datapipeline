terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }

  backend "s3" {
    bucket       = "muzi-capetown-airbnb-tfstate-2026"
    key          = "capetown-airbnb/terraform.tfstate"
    region       = "af-south-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region
}

resource "aws_s3_bucket" "raw" {
  bucket = var.bucket_name

  tags = {
    Project   = "capetown-airbnb"
    ManagedBy = "terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "raw" {
  bucket                  = aws_s3_bucket.raw.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}