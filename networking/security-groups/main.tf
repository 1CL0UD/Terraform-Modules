########################################
# Security Groups Module
# 
# Thin wrapper that creates multiple security groups
# with the same resource structure as the EC2 module,
# enabling clean state migration.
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

resource "aws_security_group_rule" "egress" {
  for_each = var.security_groups

  type              = "egress"
  security_group_id = aws_security_group.this[each.key].id

  cidr_blocks = lookup(each.value, "egress_cidr_blocks", ["0.0.0.0/0"])
  from_port   = lookup(each.value, "egress_from_port", 0)
  protocol    = lookup(each.value, "egress_protocol", "-1")
  to_port     = lookup(each.value, "egress_to_port", 0)
}

########################################
# Ingress Rules
########################################

locals {
  # Flatten ingress rules that use CIDR blocks, Self, or Prefix Lists
  ingress_rules_cidr = flatten([
    for sg_key, sg_config in var.security_groups : [
      for index, rule in lookup(sg_config, "ingress_rules", []) : {
        key              = "${sg_key}-${index}-cidr"
        security_group_id = aws_security_group.this[sg_key].id
        description      = rule.description
        from_port        = rule.from_port
        to_port          = rule.to_port
        protocol         = rule.protocol
        cidr_blocks      = rule.cidr_blocks
        ipv6_cidr_blocks = rule.ipv6_cidr_blocks
        prefix_list_ids  = rule.prefix_list_ids
        self             = rule.self
      }
      if rule.cidr_blocks != null || rule.ipv6_cidr_blocks != null || rule.prefix_list_ids != null || rule.self == true
    ]
  ])

  # Flatten ingress rules that use Source Security Groups (one rule per source SG ID)
  ingress_rules_sg = flatten([
    for sg_key, sg_config in var.security_groups : [
      for index, rule in lookup(sg_config, "ingress_rules", []) : [
        for sg_index, source_sg in lookup(rule, "security_groups", []) : {
          key                    = "${sg_key}-${index}-sg-${sg_index}"
          security_group_id      = aws_security_group.this[sg_key].id
          description            = rule.description
          from_port              = rule.from_port
          to_port                = rule.to_port
          protocol               = rule.protocol
          source_security_group_id = try(aws_security_group.this[source_sg].id, source_sg)
        }
      ]
      if rule.security_groups != null
    ]
  ])
}

resource "aws_security_group_rule" "ingress_cidr" {
  for_each = {
    for rule in local.ingress_rules_cidr : rule.key => rule
  }

  type              = "ingress"
  security_group_id = each.value.security_group_id
  description       = each.value.description

  from_port        = each.value.from_port
  to_port          = each.value.to_port
  protocol         = each.value.protocol
  
  # Conditional logic to avoid conflicts: if self is true, others must be null
  cidr_blocks      = each.value.self == true ? null : each.value.cidr_blocks
  ipv6_cidr_blocks = each.value.self == true ? null : each.value.ipv6_cidr_blocks
  prefix_list_ids  = each.value.self == true ? null : each.value.prefix_list_ids
  self             = each.value.self == true ? true : null
}

resource "aws_security_group_rule" "ingress_sg" {
  for_each = {
    for rule in local.ingress_rules_sg : rule.key => rule
  }

  type              = "ingress"
  security_group_id = each.value.security_group_id
  description       = each.value.description

  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  source_security_group_id = each.value.source_security_group_id
}
