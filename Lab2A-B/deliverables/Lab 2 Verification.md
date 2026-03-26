

## A) Direct ALB access (without SG exception)
export ALB_DNS=$(aws elbv2 describe-load-balancers \
  --names lochearn-alb01 \
  --query "LoadBalancers[0].DNSName" \
  --output text)

curl -I "https://${ALB_DNS}"

Expected (current behavior):
- Timeout / could not connect (because SG allows only CloudFront prefix list)
- OR 403 (if SG allows you through but header missing)

NOTE:
- Timeout proves SG origin cloaking.
- 403 proves ALB header rule.
The lab wants 403, so we temporarily allow our IP to reach ALB 443 to test the header rule.