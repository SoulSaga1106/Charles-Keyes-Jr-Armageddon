variable "project_name" {
  type    = string
  default = "lochearn"
}

variable "domain_name" {
  type    = string
  default = "keyesopendoors.com"
}

variable "app_subdomain" {
  type    = string
  default = "app"
}

variable "alarm_email" {
  type    = string
  default = "cekdesigns@gmail.com"
}

variable "tokyo_vpc_cidr" {
  type    = string
  default = "10.42.0.0/16"
}

variable "tokyo_public_subnet_cidrs" {
  type    = list(string)
  default = ["10.42.1.0/24", "10.42.2.0/24"]
}

variable "tokyo_private_app_subnet_cidrs" {
  type    = list(string)
  default = ["10.42.11.0/24", "10.42.12.0/24"]
}

variable "tokyo_private_db_subnet_cidrs" {
  type    = list(string)
  default = ["10.42.21.0/24", "10.42.22.0/24"]
}

variable "tokyo_azs" {
  type    = list(string)
  default = ["ap-northeast-1a", "ap-northeast-1c"]
}

variable "saopaulo_vpc_cidr" {
  type    = string
  default = "10.52.0.0/16"
}

variable "db_password" {
  type    = string
  default = "Keyesopendoors1$"
}

variable "route53_zone_id" {
  type    = string
  default = "Z03793272TL3TG1DPE8DP"
}

