variable "project_name" {
  type    = string
  default = "lochearn"
}

variable "alarm_email" {
  type    = string
  default = "cekdesigns@gmail.com"
}

variable "saopaulo_vpc_cidr" {
  type    = string
  default = "10.52.0.0/16"
}

variable "saopaulo_public_subnet_cidrs" {
  type    = list(string)
  default = ["10.52.1.0/24", "10.52.2.0/24"]
}

variable "saopaulo_private_app_subnet_cidrs" {
  type    = list(string)
  default = ["10.52.11.0/24", "10.52.12.0/24"]
}

variable "saopaulo_private_db_subnet_cidrs" {
  type    = list(string)
  default = ["10.52.21.0/24", "10.52.22.0/24"]
}

variable "saopaulo_azs" {
  type    = list(string)
  default = ["sa-east-1a", "sa-east-1c"]
}