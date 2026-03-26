############################################
# Locals (naming convention: lochearn-*)
############################################
locals {
  name_prefix = var.project_name

  ports_http  = 80
  ports_ssh   = 22
  ports_https = 443
  db_port     = 3306

  tcp_protocol   = "tcp"
  udp_protocol   = "udp"
  all_ip_address = "0.0.0.0/0"

  # For AWS SG rules, "all protocols" is represented by ip_protocol = "-1".
  # When ip_protocol = "-1", AWS expects from_port/to_port to be 0.
  all_ports    = 0
  all_protocol = "-1"

  # App / Observability
  cw_log_group_name   = "/lab/${var.project_name}/app"
  cw_metric_namespace = "Lab/${var.project_name}"
  cw_metric_name      = "DBConnectionErrors"

  # Fully qualified domain name (FQDN)
  lochearn_app_fqdn = "${var.app_subdomain}.${var.domain_name}"

  # Decide which Hosted Zone ID to use
  # If Terraform manages Route53 → use created zone ID
  # If not → use the one provided via variable
  lochearn_zone_id = var.route53_hosted_zone_id

  # VPC Endpoints (optional bonus)
  interface_endpoint_services = toset([
    "ssm",
    "ec2messages",
    "ssmmessages",
    "logs",
    "secretsmanager",
    "kms"

  ])
}
