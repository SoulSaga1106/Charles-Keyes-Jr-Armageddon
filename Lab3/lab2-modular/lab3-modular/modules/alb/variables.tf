variable "name_prefix" {
  description = "Naming prefix for resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the ALB and target group"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security group ID for the ALB"
  type        = string
}

variable "target_instance_id" {
  description = "EC2 instance ID to register in the target group"
  type        = string
}

variable "app_port" {
  description = "Application port on the EC2 instance"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Health check path for the target group"
  type        = string
  default     = "/"
}

variable "origin_verify_header_name" {
  description = "Secret header name expected from CloudFront"
  type        = string
}

variable "origin_verify_header_value" {
  description = "Secret header value expected from CloudFront"
  type        = string
  sensitive   = true
}
