############################################
# Lab 2 — Origin Cloaking Header Gate
############################################

resource "random_password" "lochearn_origin_header_value01" {
  length  = 32
  special = false
}

resource "aws_ssm_parameter" "lochearn_origin_header_value_param01" {
  name  = "/lab2/lochearn/origin_header_value"
  type  = "SecureString"
  value = random_password.lochearn_origin_header_value01.result
}

############################################
# Allow requests WITH secret header
############################################
resource "aws_lb_listener_rule" "lochearn_origin_allow_rule" {
  listener_arn = aws_lb_listener.lochearn_https_listener01.arn
  priority     = 21

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lochearn_tg01.arn
  }

  condition {
    http_header {
      http_header_name = "X-Major-Key"
      values           = [random_password.lochearn_origin_header_value01.result]
    }
  }
}

############################################
# Block everything else
############################################
resource "aws_lb_listener_rule" "lochearn_origin_block_rule" {
  listener_arn = aws_lb_listener.lochearn_https_listener01.arn
  priority     = 200

  action {
    type = "fixed-response"

    fixed_response {
      status_code  = "403"
      content_type = "text/plain"
      message_body = "Forbidden"
    }
  }

  condition {
    path_pattern {
      values = ["/*"]
    }
  }
}