provider "aws" {
  region = var.aws_region
}

#  VPC
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name_tag}-vpc"
  }
}

#  Subnets
resource "aws_subnet" "this" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.tier == "public" ? true : false

  tags = {
    Name = "${var.name_tag}-${each.key}"
    Tier = each.value.tier
  }
}

#  Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name_tag}-igw"
  }
}

#  Elastic IP
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "${var.name_tag}-nat-eip"
  }
}

#  NAT Gateway (in public subnet)
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.this["public-az1"].id

  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "${var.name_tag}-nat"
  }
}

#  Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name_tag}-public-rt"
  }
}

#  Public Route → Internet
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

#  Private App Route Table (with NAT)
resource "aws_route_table" "private_app" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name_tag}-private-app-rt"
  }
}

resource "aws_route" "private_app_nat" {
  route_table_id         = aws_route_table.private_app.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}

#  Private DB Route Table (NO INTERNET)
resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name_tag}-private-db-rt"
  }
}

#  Route Table Association 
resource "aws_route_table_association" "this" {
  for_each = var.subnets

  subnet_id = aws_subnet.this[each.key].id

  route_table_id = (
    each.value.tier == "public" ? aws_route_table.public.id :
    each.value.tier == "private-app" ? aws_route_table.private_app.id :
    aws_route_table.private_db.id
  )
}

# resource "aws_subnet" "public-1" {
#   vpc_id     = aws_vpc.this.id
#   cidr_block = var.public_subnet_cidr_az1
#   availability_zone = var.availability_zone1
#   map_public_ip_on_launch = true

#   tags = { Name = "${var.name_tag}-public-az1" }
# }
# resource "aws_subnet" "public-1" {
#   vpc_id     = aws_vpc.this.id
#   cidr_block = var.public_subnet_cidr_az1
#   availability_zone = var.availability_zone1
#   map_public_ip_on_launch = true

#   tags = { Name = "${var.name_tag}-public-az1" }
# }
# you should use for_each when creating multiple subnets
# because it makes your code clean, reusable, and scalable.

# Instead of writing separate resources again and again,
# you can create all subnets using one block.

