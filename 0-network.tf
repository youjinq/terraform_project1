#1. create a new vpc  
resource "aws_vpc" "main" {
  cidr_block = var.vpc_subnet

  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    #name就是GUI名字,注意大小写,其他还有 Project, Owner
    # local 是内部定义边数
    Name = "${local.env}-main"
  }
}

#2. create igw and assoicate with VPC
#vpc -> igw 
#
resource "aws_internet_gateway" "gw1" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "public_rr_route_gw"
  }

}

# igw 
# resource "aws_internet_gateway_attachment" "example" {
#   internet_gateway_id = aws_internet_gateway.gw1.id
#   vpc_id              = aws_vpc.main.id
# }

#3. create new subnet and assocaite with VPC
#subnet -> VPC -AZ
resource "aws_subnet" "main" {
  for_each = local.subnets

  vpc_id = aws_vpc.main.id
  # 自动计算 CIDR：例如 10.0.0.0/24, 10.0.1.0/24 ...
  cidr_block = cidrsubnet(aws_vpc.main.cidr_block, 8, each.value.cidr_index)
  # 自动选择 AZ
  availability_zone = data.aws_availability_zones.available.names[each.value.az_index]
  tags = {
    Name        = "rr-project-${each.key}" # 结果如: rr-project-public_1a
    Description = each.value.desc
    Tier        = split("_", each.key)[0] # 自动打标签: public/private/db
  }
}

#4. create route table and associated
resource "aws_route_table" "public_web" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw1.id
  }

  tags = {
    Name = "rr_public_rt"
  }
}
#4.1 create association btwn route table to public subnets
#如何从一堆资源中“过滤”出一部分来进行批量操作。
# each.value.tags["Tiers"]
resource "aws_route_table_association" "public_assoc" {
    # return as new filter map {k,v} for for_each
  for_each = {
    for k, v in aws_subnet.main : k => v
    if v.tags["Tier"] == "public"
  }
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public_web.id
}