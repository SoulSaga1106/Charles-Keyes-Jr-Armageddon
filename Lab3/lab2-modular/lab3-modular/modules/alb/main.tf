############################################
# Application Load Balancer
############################################
resource "aws_lb" "lochearn_alb01" {
  name               = "${var.name_prefix}-alb01"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name = "${var.name_prefix}-alb01"
  }
}

############################################
# Target Group
############################################
resource "aws_lb_target_group" "lochearn_tg01" {
  name        = "${var.name_prefix}-tg01"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = var.health_check_path
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.name_prefix}-tg01"
  }
}

############################################
# Register EC2 in Target Group
############################################
resource "aws_lb_target_group_attachment" "lochearn_app01" {
  target_group_arn = aws_lb_target_group.lochearn_tg01.arn
  target_id        = var.target_instance_id
  port             = var.app_port
}

############################################
# HTTP Listener
############################################
resource "aws_lb_listener" "lochearn_http_80" {
  load_balancer_arn = aws_lb.lochearn_alb01.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Access denied"
      status_code  = "403"
    }
  }
}

############################################
# Forward only when CloudFront secret header matches
############################################
resource "aws_lb_listener_rule" "lochearn_cf_header_forward" {
  listener_arn = aws_lb_listener.lochearn_http_80.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lochearn_tg01.arn
  }

  condition {
    http_header {
      http_header_name = var.origin_verify_header_name
      values           = [var.origin_verify_header_value]
    }
  }
}
