resource "aws_network_acl" "tgw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "tgw-nacl"
  }
}

resource "aws_network_acl_rule" "allow_ingress_tgw" {
  network_acl_id = aws_network_acl.tgw.id
  rule_number    = 100
  egress         = false
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}

resource "aws_network_acl_rule" "allow_egress_tgw" {
  network_acl_id = aws_network_acl.tgw.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}

resource "aws_network_acl_association" "tgw" {
  count = length(aws_subnet.tgw)

  network_acl_id = aws_network_acl.tgw.id
  subnet_id      = aws_subnet.tgw[count.index].id

  depends_on = [aws_subnet.tgw]
}