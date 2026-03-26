# Lab 1C + Bonus A-E Clean Folder

This folder is a cleaned subset of your uploaded project intended to focus only on:
- Lab 1C core
- Bonus A
- Bonus B
- Bonus C
- Bonus D
- Bonus E

It intentionally excludes Lab 2A and Lab 2B files so `terraform init/plan/apply/destroy` are less likely to break from cross-lab references.

## Included Terraform files
- Core Lab 1C: `00-locals.tf` through `20-cloudwatch_logs.tf`
- Bonus A: `bonus_a.tf`
- Bonus B-E support:
  - `bonus_b_ALB.tf`
  - `bonus_b_route53.tf`
  - `bonus_b_logging_route53_apex.tf`
  - `bonus_b_waf_logging.tf`
  - `05-outputs.tf`

## Not included
- Any `lab2A*` files
- Any `lab2B*` files
- provider binaries in `.terraform/`
- old state backups

## Before you run it
1. Open `terraform.tfvars`
2. Verify values like:
   - `db_password`
   - `my_ip_cidr`
   - `domain_name`
   - `route53_hosted_zone_id` if you are not creating the zone in Terraform
3. Run:
   - `terraform init`
   - `terraform validate`
   - `terraform plan`

## Important Route 53 note
`bonus_b_route53.tf` still has `prevent_destroy = true` on the hosted zone. That protects your nameservers from changing, but it will block a full destroy of the zone unless you remove that lifecycle rule or remove the zone from state first.

## Suggested workflow
Use this folder only for Lab 1C through Bonus E.
Do not mix Lab 2 files back into this folder.


Patched on 2026-03-07:
- EC2 user_data now points to 1c_user_data.sh
- Added bonus_b_acm_alb_cert.tf so the ALB HTTPS listener has a declared ACM certificate validation resource
