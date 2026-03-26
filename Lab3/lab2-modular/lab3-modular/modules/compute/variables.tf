variable "name_prefix" {
  description = "Naming prefix for resources"
  type        = string
}

variable "subnet_id" {
  description = "Private app subnet ID where EC2 will be launched"
  type        = string
}

variable "ec2_sg_id" {
  description = "Security group ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 80
}