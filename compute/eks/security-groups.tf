################################################################################
# Custom Security Groups
################################################################################

resource "aws_security_group" "custom" {
  for_each = var.custom_security_groups

  name        = lookup(each.value, "name", "${var.project_name}-${var.env}-${each.key}-sg")
  description = each.value.description
  vpc_id      = var.vpc_id

  tags = merge(
    {
      Name        = lookup(each.value, "name", "${var.project_name}-${var.env}-${each.key}-sg")
      Environment = var.env
    },
    var.tags
  )

  lifecycle {
    create_before_destroy = true
  }
}

################################################################################
# Ingress Rules
################################################################################

locals {
  ingress_rules = flatten([
    for sg_key, sg_config in var.custom_security_groups : [
      for idx, rule in sg_config.ingress_rules : {
        key               = "${sg_key}-ingress-${idx}"
        security_group_id = aws_security_group.custom[sg_key].id
        description       = rule.description
        from_port         = rule.from_port
        to_port           = rule.to_port
        protocol          = rule.protocol
        cidr_blocks       = rule.cidr_blocks
        security_groups   = rule.security_groups
        self              = rule.self
      }
    ]
  ])
}

resource "aws_security_group_rule" "ingress" {
  for_each = { for rule in local.ingress_rules : rule.key => rule }

  type              = "ingress"
  security_group_id = each.value.security_group_id
  description       = each.value.description

  from_port = each.value.from_port
  to_port   = each.value.to_port
  protocol  = each.value.protocol

  cidr_blocks = each.value.cidr_blocks
  self        = each.value.self

  # Handle source security groups separately if specified
  source_security_group_id = length(coalesce(each.value.security_groups, [])) > 0 ? each.value.security_groups[0] : null
}

################################################################################
# Egress Rules
################################################################################

locals {
  egress_rules = flatten([
    for sg_key, sg_config in var.custom_security_groups : [
      for idx, rule in sg_config.egress_rules : {
        key               = "${sg_key}-egress-${idx}"
        security_group_id = aws_security_group.custom[sg_key].id
        description       = rule.description
        from_port         = rule.from_port
        to_port           = rule.to_port
        protocol          = rule.protocol
        cidr_blocks       = rule.cidr_blocks
      }
    ]
  ])
}

resource "aws_security_group_rule" "egress" {
  for_each = { for rule in local.egress_rules : rule.key => rule }

  type              = "egress"
  security_group_id = each.value.security_group_id
  description       = each.value.description

  from_port   = each.value.from_port
  to_port     = each.value.to_port
  protocol    = each.value.protocol
  cidr_blocks = each.value.cidr_blocks
}
