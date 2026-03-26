
provider "aws" {
  region = var.aws_region
}

# Alias provider for CloudFront-required resources (ACM/WAF) in us-east-1
provider "aws" {
  alias  = "use1"
  region = "us-east-1"
}