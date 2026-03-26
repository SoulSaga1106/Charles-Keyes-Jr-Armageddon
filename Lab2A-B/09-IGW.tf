############################################
#Internet Gateway
############################################
resource "aws_internet_gateway" "lochearn_igw01" {
  vpc_id = aws_vpc.lochearn_vpc01.id
  tags   = { Name = "${local.name_prefix}-igw01" }

}