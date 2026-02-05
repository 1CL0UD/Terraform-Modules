########################################
# KMS Keys
########################################

resource "aws_kms_key" "this" {
  for_each = var.keys

  description             = "${each.value.description} for ${var.project_name}"
  deletion_window_in_days = lookup(each.value, "deletion_window_in_days", 7)
  enable_key_rotation     = lookup(each.value, "enable_key_rotation", false)
  is_enabled              = lookup(each.value, "is_enabled", true)

  key_specification {
    customer_master_key_specification = lookup(each.value, "customer_master_key_specification", null)
    key_usage                         = lookup(each.value, "key_usage", "ENCRYPT_DECRYPT")
  }

  dynamic "policy" {
    for_each = lookup(each.value, "policy", null) != null ? [true] : []
    content {
      policy                          = each.value.policy
      bypass_policy_lock_safety_check = lookup(each.value, "bypass_policy_lock_safety_check", false)
    }
  }

  dynamic "multi_region" {
    for_each = lookup(each.value, "multi_region", false) == true ? [true] : []
    content {
      primary_region = multi_region.value.primary_region
    }
  }

  tags = merge(
    {
      Name = lookup(each.value, "name", "${var.project_name}-${var.env}-${each.key}-key")
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )
}

########################################
# KMS Aliases
########################################

resource "aws_kms_alias" "this" {
  for_each = var.keys

  name          = each.value.alias_name
  target_key_id = aws_kms_key.this[each.key].id
}
