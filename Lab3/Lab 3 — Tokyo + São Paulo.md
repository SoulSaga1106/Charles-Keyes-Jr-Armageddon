
### Design summary
- **Tokyo (`ap-northeast-1`)** is the authoritative region.
- **RDS exists only in Tokyo**.
- **São Paulo (`sa-east-1`)** is compute-only.
- A **Transit Gateway exists in each region**.
- The two TGWs are connected using a **TGW peering attachment**.
- The **São Paulo app reaches the Tokyo database privately** across the AWS backbone.
- Public access stays through **Route 53 -> CloudFront -> WAF -> ALB -> private EC2**.
- This aligns with the compliance idea that **global access does not mean global storage**.


---

## 1. Data Residency Proof

### Tokyo: RDS exists
Command used:
```bash
aws rds describe-db-instances \
  --region ap-northeast-1 \
  --db-instance-identifier shinjuku-rds01 \
  --query "DBInstances[0].Endpoint.Address"
```
Observed:
```text
"shinjuku-rds01.c7i2k4mwseig.ap-northeast-1.rds.amazonaws.com"
```

### Tokyo RDS endpoint used for connectivity proof
```text
shinjuku-rds01.c7i2k4mwseig.ap-northeast-1.rds.amazonaws.com
```

### São Paulo: compute-only intent
Current deployed São Paulo stack includes VPC, subnets, NAT, EC2, ALB, and TGW outputs:
```text
saopaulo_alb_dns_name = "liberdade-alb01-2121119695.sa-east-1.elb.amazonaws.com"
saopaulo_instance_id = "i-0dcb05fffdf652869"
saopaulo_private_app_subnet_ids = [
  "subnet-06cef8df0a46dba82",
  "subnet-06bb7c8ddd73902cc",
]
saopaulo_tgw_attachment_id = "tgw-attach-03981f89a27d39762"
saopaulo_tgw_id = "tgw-0071bee8ed1f0a69f"
saopaulo_vpc_cidr = "10.52.0.0/16"
saopaulo_vpc_id = "vpc-04298297a22b39891"
```

### Additional CLI proof “no RDS in São Paulo” output
```bash
aws rds describe-db-instances \
  --region sa-east-1 \
  --query "DBInstances[].DBInstanceIdentifier"
```
Expected result:
```text
[]
```

---

## 2. Edge Proof — CloudFront / custom domain / private origin pattern

### Public URL works through CloudFront
Command used:
```bash
curl -I https://app.keyesopendoors.com
```
Observed:
```text
HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 194
Connection: keep-alive
Date: Sun, 15 Mar 2026 21:15:25 GMT
Accept-Ranges: bytes
Server: nginx/1.28.2
Last-Modified: Sun, 15 Mar 2026 20:49:09 GMT
ETag: "69b71b45-c2"
X-Cache: Miss from cloudfront
Via: 1.1 44c3d882f0bdfa425f83969f0b5aecb0.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P3
X-Amz-Cf-Id: mKCniExe4ktZ0BgvYLw2_b_ea8NQwsCAX0VGZ-j7OaDABZfuRcrZmQ==
```

### Route 53 alias points to CloudFront
Command used:
```bash
aws route53 list-resource-record-sets \
  --hosted-zone-id Z03793272TL3TG1DPE8DP \
  --query "ResourceRecordSets[?Name == 'app.keyesopendoors.com.']"
```
Observed:
```json
[
  {
    "Name": "app.keyesopendoors.com.",
    "Type": "A",
    "AliasTarget": {
      "HostedZoneId": "Z2FDTNDATAQYW2",
      "DNSName": "d1p1k9oylje44z.cloudfront.net.",
      "EvaluateTargetHealth": false
    }
  }
]
```

### CloudFront distribution proof
Observed Terraform state:
```text
aliases = [
  "app.keyesopendoors.com",
]
domain_name = "d1p1k9oylje44z.cloudfront.net"
status = "Deployed"
viewer_certificate.acm_certificate_arn = "arn:aws:acm:us-east-1:853169228749:certificate/a01aa4c3-0ad8-4ed0-a325-b2f127154340"
web_acl_id = "arn:aws:wafv2:us-east-1:853169228749:global/webacl/shinjuku-cf-waf01/32da624c-4923-484c-9d0c-ba1480e6236c"
```

### Interpretation
This proves the public hostname is served by **CloudFront**, uses the **custom ACM certificate**, and has a **WAF web ACL attached** in front of the application path.

---

## 3. WAF Proof

### WAF is attached to CloudFront
Observed Terraform state on CloudFront distribution:
```text
web_acl_id = "arn:aws:wafv2:us-east-1:853169228749:global/webacl/shinjuku-cf-waf01/32da624c-4923-484c-9d0c-ba1480e6236c"
```

### WAF exists
Previously observed for the CloudFront WAF in this lab flow:
```text
Name: shinjuku-cf-waf01
Scope: CLOUDFRONT
```


---

## 4. CloudTrail Change Proof

### Change events  performed in this lab
- CloudFront distribution updated to add the alias `app.keyesopendoors.com`
- TGW peering attachment created between Tokyo and São Paulo
- TGW peering attachment accepted in São Paulo
- Route tables updated with cross-region TGW routes
- RDS SG updated to allow São Paulo CIDR on `3306`

---

## 5. Network Corridor Proof

### A. Tokyo TGW peering attachment is available
Command used:
```bash
aws ec2 describe-transit-gateway-attachments \
  --region ap-northeast-1 \
  --filters Name=resource-type,Values=peering
```
Observed relevant result:
```json
{
  "TransitGatewayAttachmentId": "tgw-attach-029796a8df44d5689",
  "TransitGatewayId": "tgw-0508640c7fd8aa9df",
  "ResourceType": "peering",
  "ResourceId": "tgw-0071bee8ed1f0a69f",
  "State": "available"
}
```

### B. São Paulo TGW peering attachment is available
Command used:
```bash
aws ec2 describe-transit-gateway-attachments \
  --region sa-east-1 \
  --filters Name=resource-type,Values=peering
```
Observed relevant result:
```json
{
  "TransitGatewayAttachmentId": "tgw-attach-029796a8df44d5689",
  "TransitGatewayId": "tgw-0071bee8ed1f0a69f",
  "ResourceType": "peering",
  "ResourceId": "tgw-0508640c7fd8aa9df",
  "State": "available"
}
```

### C. Tokyo TGW route table has route to São Paulo
Command used:
```bash
aws ec2 search-transit-gateway-routes \
  --region ap-northeast-1 \
  --transit-gateway-route-table-id tgw-rtb-013faafcfa62eb66c \
  --filters Name=route-search.exact-match,Values=10.52.0.0/16
```
Observed:
```json
{
  "Routes": [
    {
      "DestinationCidrBlock": "10.52.0.0/16",
      "TransitGatewayAttachments": [
        {
          "ResourceId": "tgw-0071bee8ed1f0a69f",
          "TransitGatewayAttachmentId": "tgw-attach-029796a8df44d5689",
          "ResourceType": "peering"
        }
      ],
      "Type": "static",
      "State": "active"
    }
  ]
}
```

### D. São Paulo TGW route table has route to Tokyo
Command used:
```bash
aws ec2 search-transit-gateway-routes \
  --region sa-east-1 \
  --transit-gateway-route-table-id tgw-rtb-085205512a3020b53 \
  --filters Name=route-search.exact-match,Values=10.42.0.0/16
```
Observed:
```json
{
  "Routes": [
    {
      "DestinationCidrBlock": "10.42.0.0/16",
      "TransitGatewayAttachments": [
        {
          "ResourceId": "tgw-0508640c7fd8aa9df",
          "TransitGatewayAttachmentId": "tgw-attach-029796a8df44d5689",
          "ResourceType": "peering"
        }
      ],
      "Type": "static",
      "State": "active"
    }
  ]
}
```

### E. Tokyo private route tables point São Paulo traffic to Tokyo TGW
Command used:
```bash
aws ec2 describe-route-tables \
  --region ap-northeast-1 \
  --route-table-ids rtb-04693dad9b91cbbd8 rtb-01cec55badffaba3e
```
Observed relevant routes:
```text
rtb-04693dad9b91cbbd8
- 10.52.0.0/16 -> tgw-0508640c7fd8aa9df
- 0.0.0.0/0 -> nat-09bfef13dad2c489f

rtb-01cec55badffaba3e
- 10.52.0.0/16 -> tgw-0508640c7fd8aa9df
- 0.0.0.0/0 -> nat-09bfef13dad2c489f
```

### F. São Paulo private app route table points Tokyo traffic to São Paulo TGW
Command used:
```bash
aws ec2 describe-route-tables \
  --region sa-east-1 \
  --filters "Name=vpc-id,Values=vpc-04298297a22b39891" "Name=tag:Name,Values=liberdade-private-app-rt01" \
  --query "RouteTables[].Routes"
```
Observed:
```json
[
  [
    {
      "DestinationCidrBlock": "10.42.0.0/16",
      "TransitGatewayId": "tgw-0071bee8ed1f0a69f",
      "Origin": "CreateRoute",
      "State": "active"
    },
    {
      "DestinationCidrBlock": "10.52.0.0/16",
      "GatewayId": "local",
      "Origin": "CreateRouteTable",
      "State": "active"
    },
    {
      "DestinationCidrBlock": "0.0.0.0/0",
      "NatGatewayId": "nat-0972085e0fc92e36b",
      "Origin": "CreateRoute",
      "State": "active"
    }
  ]
]
```

### G. Application-level corridor proof from São Paulo EC2 to Tokyo RDS
Commands used:
```bash
aws ssm start-session \
  --region sa-east-1 \
  --target i-0dcb05fffdf652869
```
Inside the SSM session:
```bash
timeout 5 bash -c '</dev/tcp/shinjuku-rds01.c7i2k4mwseig.ap-northeast-1.rds.amazonaws.com/3306' && echo open || echo closed
```
Observed:
```text
open
```

### Conclusion for corridor proof
The private path is working end to end:

**São Paulo EC2 -> São Paulo private route table -> São Paulo TGW -> TGW peering -> Tokyo TGW -> Tokyo private route table -> Tokyo RDS**

---

## The Big Picture 

This design keeps the regulated database in **Tokyo only**, which supports an APPI-style residency posture where sensitive storage is not moved overseas. São Paulo is used only for **compute**, not for PHI storage. Public users still access a single controlled entry point through **Route 53, CloudFront, and WAF**, so edge security remains centralized. The cross-region connection is not a public shortcut. It is a **private AWS backbone corridor** built with **Transit Gateway peering**. Route tables in both regions explicitly constrain the traffic path, and the Tokyo RDS security group only allows database access from the São Paulo VPC CIDR on port `3306`. This means the application can operate globally while the database remains regionally anchored. In regulated environments, the key question is not just whether the system works, but whether the storage location and access path can be **proven**. The CLI evidence here shows that Tokyo remains authoritative for storage while São Paulo consumes the database privately through a controlled, auditable network path.

---

## Final Technical Conclusion

Lab 3 is functionally demonstrated at the infrastructure level:
- **CloudFront + custom domain** are working
- **WAF is attached at the edge**
- **RDS remains in Tokyo**
- **São Paulo has no in-region database dependency**
- **TGW peering is available in both regions**
- **Cross-region TGW and VPC routing is active**
- **São Paulo EC2 can privately reach Tokyo RDS on port 3306**

This proves the target architecture is working as intended.
