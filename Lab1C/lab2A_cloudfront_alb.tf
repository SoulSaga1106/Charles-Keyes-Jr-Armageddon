############################################
#CloudFront Distribution
############################################

resource "aws_cloudfront_distribution" "lochearn_cf01" {

  enabled = true
  comment = "lochearn Lab2 CloudFront -> ALB"

  aliases = [
    var.domain_name,
    "${var.app_subdomain}.${var.domain_name}"
  ]

  origin {
    domain_name = "origin.${var.domain_name}"
    origin_id   = "lochearn-alb-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }

    custom_header {
      name  = "X-Major-Key"
      value = random_password.lochearn_origin_header_value01.result
    }
  }


  ##########################################################
  # Default behavior = safe fallback
  ##########################################################
  default_cache_behavior {
    target_origin_id       = "lochearn-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods  = ["GET", "HEAD"]

    compress = true

    cache_policy_id          = aws_cloudfront_cache_policy.lochearn_cache_api_disabled01.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer01.id
  }

  ##########################################################
  # Ordered behavior = /api/public-feed
  ##########################################################
  ordered_cache_behavior {
    path_pattern           = "/api/public-feed"
    target_origin_id       = "lochearn-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    compress = true

    cache_policy_id          = data.aws_cloudfront_cache_policy.lochearn_use_origin_cache_headers01.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer_except_host01.id
  }

  ##########################################################
  # Ordered behavior = /api/*
  ##########################################################
  ordered_cache_behavior {
    path_pattern           = "/api/*"
    target_origin_id       = "lochearn-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods  = ["GET", "HEAD"]

    compress = true

    cache_policy_id          = aws_cloudfront_cache_policy.lochearn_cache_api_disabled01.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer01.id
  }

  ##########################################################
  # Ordered behavior = /static/*
  ##########################################################
  ordered_cache_behavior {
    path_pattern           = "/static/*"
    target_origin_id       = "lochearn-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    compress = true

    cache_policy_id            = aws_cloudfront_cache_policy.lochearn_cache_static01.id
    origin_request_policy_id   = aws_cloudfront_origin_request_policy.lochearn_orp_static01.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.lochearn_rsp_static01.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.lochearn_cf_acm_cert_arn_use1
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  web_acl_id = aws_wafv2_web_acl.lochearn_cf_waf01.arn
}

############################################
# CloudFront managed policy lookups
############################################

data "aws_cloudfront_origin_request_policy" "lochearn_orp_all_viewer01" {
  name = "Managed-AllViewer"
}

data "aws_cloudfront_origin_request_policy" "lochearn_orp_all_viewer_except_host01" {
  name = "Managed-AllViewerExceptHostHeader"
}

data "aws_cloudfront_cache_policy" "lochearn_use_origin_cache_headers01" {
  name = "Managed-CachingDisabled"
}