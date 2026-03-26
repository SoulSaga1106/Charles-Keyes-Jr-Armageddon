terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Replace with your real backend later
  # backend "s3" {
  #   bucket = "YOUR-TF-STATE-BUCKET"
  #   key    = "lab3/tokyo/terraform.tfstate"
  #   region = "us-east-1"
  # }
}