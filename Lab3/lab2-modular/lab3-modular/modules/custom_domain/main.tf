resource "aws_acm_certificate" "lochearn_cf_cert01" {
  domain_name       = var.fqdn
  validation_method = "DNS"

  tags = {
    Name = "${var.fqdn}-cert"
  }

  lifecycle {
    create_before_destroy = true
  }
}

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}