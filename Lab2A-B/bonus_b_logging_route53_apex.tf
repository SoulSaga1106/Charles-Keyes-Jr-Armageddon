############################################
# Bonus D — Apex ALIAS + ALB Access Logs (S3)
############################################

############################################
# Route53 Apex ALIAS: keyesopendoors.com -> ALB
############################################

# Explanation: The apex is the “main front gate” — people type the base domain.
# resource "aws_route53_record" "lochearn_apex_alias01" {
#   zone_id = local.lochearn_zone_id
#   name    = var.domain_name
#   type    = "A"

#   alias {
#     name                   = aws_lb.lochearn_alb01.dns_name
#     zone_id                = aws_lb.lochearn_alb01.zone_id
#     evaluate_target_health = true
#   }
# }

############################################
# S3 Bucket for ALB Access Logs
############################################

# Explanation: This bucket is the black box — ALB drops request logs here for audits/IR.
resource "aws_s3_bucket" "lochearn_alb_logs_bucket01" {
  count         = var.enable_alb_access_logs ? 1 : 0
  bucket        = "${var.project_name}-alb-logs-${data.aws_caller_identity.lochearn_self01.account_id}"
  force_destroy = true
}

# Explanation: Block public access — logs should never be public.
resource "aws_s3_bucket_public_access_block" "lochearn_alb_logs_pab01" {
  count  = var.enable_alb_access_logs ? 1 : 0
  bucket = aws_s3_bucket.lochearn_alb_logs_bucket01[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true


}

# Explanation: ALB requires ACL support (bucket-owner-full-control).
# If you enforce BucketOwnerEnforced, ALB log delivery will fail.
resource "aws_s3_bucket_ownership_controls" "lochearn_alb_logs_own01" {
  count  = var.enable_alb_access_logs ? 1 : 0
  bucket = aws_s3_bucket.lochearn_alb_logs_bucket01[0].id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "lochearn_alb_logs_acl01" {
  count  = var.enable_alb_access_logs ? 1 : 0
  bucket = aws_s3_bucket.lochearn_alb_logs_bucket01[0].id
  acl    = "private"

  depends_on = [aws_s3_bucket_ownership_controls.lochearn_alb_logs_own01]
}

############################################
# Bucket Policy to allow ALB to write logs
############################################

# Explanation: ELB has a region-specific service account that must be allowed to write.
data "aws_elb_service_account" "lochearn_elb_sa01" {}

resource "aws_s3_bucket_policy" "lochearn_alb_logs_policy01" {
  count  = var.enable_alb_access_logs ? 1 : 0
  bucket = aws_s3_bucket.lochearn_alb_logs_bucket01[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Needed so ELB can confirm your bucket permissions
      {
        Sid    = "AWSALBLogsGetBucketAcl"
        Effect = "Allow"
        Principal = {
          AWS = data.aws_elb_service_account.lochearn_elb_sa01.arn
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.lochearn_alb_logs_bucket01[0].arn
      },

      # Allow ELB to write log objects
      {
        Sid    = "AWSALBLogsPutObject"
        Effect = "Allow"
        Principal = {
          AWS = data.aws_elb_service_account.lochearn_elb_sa01.arn
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.lochearn_alb_logs_bucket01[0].arn}/${var.alb_access_logs_prefix}/AWSLogs/${data.aws_caller_identity.lochearn_self01.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}