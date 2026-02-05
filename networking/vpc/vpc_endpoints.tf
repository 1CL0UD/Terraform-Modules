resource "aws_vpc_endpoint" "s3" {
  vpc_id          = aws_vpc.main.id
  service_name    = "com.amazonaws.${var.region}.s3"
  route_table_ids = concat(var.s3_endpoint_route_table_ids, [aws_route_table.tgw.id, aws_route_table.private.id])

  tags = {
    Name = "s3-vpc-endpoint"
  }
}

# SSM VPC Endpoints for private subnet SSM access
resource "aws_vpc_endpoint" "ssm" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.region}.ssm"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = false

  security_group_ids = [aws_security_group.vpce.id]
  subnet_ids         = aws_subnet.app[*].id

  tags = {
    Name = "ssm-vpc-endpoint"
  }
}

resource "aws_vpc_endpoint" "ec2messages" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.region}.ec2messages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = false

  security_group_ids = [aws_security_group.vpce.id]
  subnet_ids         = aws_subnet.app[*].id

  tags = {
    Name = "ec2messages-vpc-endpoint"
  }
}

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.region}.ssmmessages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = false

  security_group_ids = [aws_security_group.vpce.id]
  subnet_ids         = aws_subnet.app[*].id

  tags = {
    Name = "ssmmessages-vpc-endpoint"
  }
}

resource "aws_vpc_endpoint" "ec2" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.region}.ec2"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = false

  security_group_ids = [aws_security_group.vpce.id]
  subnet_ids         = aws_subnet.app[*].id

  tags = {
    Name = "ec2-vpc-endpoint"
  }
}

# Security group for VPC endpoints
resource "aws_security_group" "vpce" {
  name        = "${var.project_name}-${var.env}-vpce-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidrs]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.env}-vpce-sg"
  }
}