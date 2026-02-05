########################################
# EKS Cluster Security Group
########################################
resource "aws_security_group" "cluster" {
  description = "Security Group for EKS Cluster"

  name   = "${var.project_name}-${var.env}-cluster-sg"
  vpc_id = var.vpc_id

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = "0"
    protocol    = "-1"
    self        = "false"
    to_port     = "0"
  }

  ingress {
    cidr_blocks = var.cluster_inbound_cidr_blocks
    from_port   = "0"
    protocol    = "-1"
    self        = "false"
    to_port     = "0"
  }

  tags = {
    Name = "${var.project_name}-${var.env}-cluster-sg"
  }
}

########################################
# Additional Security Groups (Optional)
########################################
resource "aws_security_group" "custom" {
  count = length(var.custom_security_groups)

  description = lookup(var.custom_security_groups[count.index], "description", "Custom EKS Security Group")

  name   = lookup(var.custom_security_groups[count.index], "name", "${var.project_name}-${var.env}-custom-sg-${count.index}")
  vpc_id = var.vpc_id

  dynamic "egress" {
    for_each = lookup(var.custom_security_groups[count.index], "egress", [])
    content {
      cidr_blocks      = lookup(egress.value, "cidr_blocks", null)
      from_port        = lookup(egress.value, "from_port", null)
      to_port          = lookup(egress.value, "to_port", null)
      protocol         = lookup(egress.value, "protocol", null)
      self             = lookup(egress.value, "self", false)
      security_groups  = lookup(egress.value, "security_groups", null)
      ipv6_cidr_blocks = lookup(egress.value, "ipv6_cidr_blocks", null)
      prefix_list_ids  = lookup(egress.value, "prefix_list_ids", null)
      description      = lookup(egress.value, "description", "")
    }
  }

  dynamic "ingress" {
    for_each = lookup(var.custom_security_groups[count.index], "ingress", [])
    content {
      cidr_blocks      = lookup(ingress.value, "cidr_blocks", null)
      from_port        = lookup(ingress.value, "from_port", null)
      to_port          = lookup(ingress.value, "to_port", null)
      protocol         = lookup(ingress.value, "protocol", null)
      self             = lookup(ingress.value, "self", false)
      security_groups  = lookup(ingress.value, "security_groups", null)
      ipv6_cidr_blocks = lookup(ingress.value, "ipv6_cidr_blocks", null)
      prefix_list_ids  = lookup(ingress.value, "prefix_list_ids", null)
      description      = lookup(ingress.value, "description", "")
    }
  }

  tags = merge(
    {
      Name = lookup(var.custom_security_groups[count.index], "name", "${var.project_name}-${var.env}-custom-sg-${count.index}")
    },
    var.custom_security_group_tags
  )
}

########################################
# Additional Custom Security Groups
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

resource "aws_security_group_rule" "egress" {
  for_each = var.security_groups

  type              = "egress"
  security_group_id = aws_security_group.this[each.key].id

  cidr_blocks = lookup(each.value, "egress_cidr_blocks", ["0.0.0.0/0"])
  from_port   = lookup(each.value, "egress_from_port", 0)
  protocol    = lookup(each.value, "egress_protocol", "-1")
  to_port     = lookup(each.value, "egress_to_port", 0)
}

locals {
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
          source_security_group_id = source_sg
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
  cidr_blocks      = each.value.cidr_blocks
  ipv6_cidr_blocks = each.value.ipv6_cidr_blocks
  prefix_list_ids  = each.value.prefix_list_ids
  self             = each.value.self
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
