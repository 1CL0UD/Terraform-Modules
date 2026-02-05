########################################
# Security Groups
########################################

resource "aws_security_group" "this" {
  for_each = var.security_groups

  description = lookup(each.value, "description", "${each.key} security group")

  name   = lookup(each.value, "name", each.key)
  vpc_id = var.vpc_id

  tags = merge(
    {
      Name = lookup(each.value, "name", each.key)
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )

  lifecycle {
    create_before_destroy = true
  }
}

########################################
# Egress Rules
########################################

locals {
  egress_rules = flatten([
    for sg_key, sg_config in var.security_groups : [
      for index, rule in lookup(sg_config, "egress", []) : {
        key               = "${sg_key}-egress-${index}"
        security_group_id = aws_security_group.this[sg_key].id
        cidr_blocks       = rule.cidr_blocks
        from_port         = rule.from_port
        to_port           = rule.to_port
        protocol          = rule.protocol
        self              = rule.self
        security_groups   = rule.security_groups
        ipv6_cidr_blocks  = rule.ipv6_cidr_blocks
        prefix_list_ids   = rule.prefix_list_ids
      }
    ]
  ])
  
  # We need to flatten further because security_groups is a list, but aws_security_group_rule takes a single source_security_group_id
  # Actually, for egress, source_security_group_id IS valid.
  # But the variable defines `security_groups` (plural list).
  # So we need to split rules: those with CIDR, those with SG list (flattened).
  
  egress_rules_cidr = [
    for rule in local.egress_rules : rule
    if rule.cidr_blocks != null || rule.ipv6_cidr_blocks != null || rule.prefix_list_ids != null || rule.self == true
  ]

  egress_rules_sg_flattened = flatten([
    for rule in local.egress_rules : [
      for sg_id in (rule.security_groups != null ? rule.security_groups : []) : {
        key                      = "${rule.key}-${sg_id}"
        security_group_id        = rule.security_group_id
        from_port                = rule.from_port
        to_port                  = rule.to_port
        protocol                 = rule.protocol
        source_security_group_id = try(aws_security_group.this[sg_id].id, sg_id)
      }
    ]
  ])
}

resource "aws_security_group_rule" "egress_cidr" {
  for_each = { for rule in local.egress_rules_cidr : rule.key => rule }

  type              = "egress"
  security_group_id = each.value.security_group_id
  
  from_port        = each.value.from_port
  to_port          = each.value.to_port
  protocol         = each.value.protocol
  
  cidr_blocks      = each.value.self == true ? null : each.value.cidr_blocks
  ipv6_cidr_blocks = each.value.self == true ? null : each.value.ipv6_cidr_blocks
  prefix_list_ids  = each.value.self == true ? null : each.value.prefix_list_ids
  self             = each.value.self == true ? true : null
}

resource "aws_security_group_rule" "egress_sg" {
  for_each = { for rule in local.egress_rules_sg_flattened : rule.key => rule }

  type              = "egress"
  security_group_id = each.value.security_group_id
  
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  source_security_group_id = each.value.source_security_group_id
}

########################################
# Ingress Rules
########################################

locals {
  ingress_rules = flatten([
    for sg_key, sg_config in var.security_groups : [
      for index, rule in lookup(sg_config, "ingress", []) : {
        key               = "${sg_key}-ingress-${index}"
        security_group_id = aws_security_group.this[sg_key].id
        description       = rule.description
        cidr_blocks       = rule.cidr_blocks
        from_port         = rule.from_port
        to_port           = rule.to_port
        protocol          = rule.protocol
        self              = rule.self
        security_groups   = rule.security_groups
        ipv6_cidr_blocks  = rule.ipv6_cidr_blocks
        prefix_list_ids   = rule.prefix_list_ids
      }
    ]
  ])

  ingress_rules_cidr = [
    for rule in local.ingress_rules : rule
    if rule.cidr_blocks != null || rule.ipv6_cidr_blocks != null || rule.prefix_list_ids != null || rule.self == true
  ]

  ingress_rules_sg_flattened = flatten([
    for rule in local.ingress_rules : [
      for sg_id in (rule.security_groups != null ? rule.security_groups : []) : {
        key                      = "${rule.key}-${sg_id}"
        security_group_id        = rule.security_group_id
        description              = rule.description
        from_port                = rule.from_port
        to_port                  = rule.to_port
        protocol                 = rule.protocol
        source_security_group_id = try(aws_security_group.this[sg_id].id, sg_id)
      }
    ]
  ])
}

resource "aws_security_group_rule" "ingress_cidr" {
  for_each = { for rule in local.ingress_rules_cidr : rule.key => rule }

  type              = "ingress"
  security_group_id = each.value.security_group_id
  description       = each.value.description

  from_port        = each.value.from_port
  to_port          = each.value.to_port
  protocol         = each.value.protocol
  
  cidr_blocks      = each.value.self == true ? null : each.value.cidr_blocks
  ipv6_cidr_blocks = each.value.self == true ? null : each.value.ipv6_cidr_blocks
  prefix_list_ids  = each.value.self == true ? null : each.value.prefix_list_ids
  self             = each.value.self == true ? true : null
}

resource "aws_security_group_rule" "ingress_sg" {
  for_each = { for rule in local.ingress_rules_sg_flattened : rule.key => rule }

  type              = "ingress"
  security_group_id = each.value.security_group_id
  description       = each.value.description

  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  source_security_group_id = each.value.source_security_group_id
}