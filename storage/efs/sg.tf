########################################
# EFS Security Groups
########################################

resource "aws_security_group" "this" {
  for_each = var.file_systems

  description = "Security group for ${each.key} EFS"

  name   = "${var.project_name}-${var.env}-${each.key}-sg"
  vpc_id = var.vpc_id

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 2049
    protocol    = "tcp"
    to_port     = 2049
  }

  dynamic "ingress" {
    for_each = lookup(each.value, "allowed_cidr_blocks", [])
    content {
      cidr_blocks = [ingress.value]
      from_port   = 2049
      protocol    = "tcp"
      to_port     = 2049
    }
  }

  tags = {
    Name = "${var.project_name}-${var.env}-${each.key}-sg"
  }
}
