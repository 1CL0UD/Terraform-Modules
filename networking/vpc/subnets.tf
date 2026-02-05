resource "aws_subnet" "public" {
  count             = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.public_subnet_cidrs, count.index)
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "public-3${substr(var.availability_zones[count.index], -1, 1)}"
    Tier = "Public"
  }
}

resource "aws_subnet" "tgw" {
  count             = length(var.tgw_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.tgw_subnet_cidrs, count.index)
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "tgw-3${substr(var.availability_zones[count.index], -1, 1)}"
    Tier = "Private"
  }
}

resource "aws_subnet" "db" {
  count             = length(var.db_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.db_subnet_cidrs, count.index)
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "db-3${substr(var.availability_zones[count.index], -1, 1)}"
    Tier = "Private"
  }
}

resource "aws_subnet" "app" {
  count             = length(var.app_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.app_subnet_cidrs, count.index)
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "app-3${substr(var.availability_zones[count.index], -1, 1)}"
    Tier = "Private"
  }
}
