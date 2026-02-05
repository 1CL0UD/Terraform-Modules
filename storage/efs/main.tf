########################################
# EFS File Systems
########################################

resource "aws_efs_file_system" "this" {
  for_each = var.file_systems

  creation_token = "${var.project_name}-${var.env}-${each.key}"

  encrypted  = lookup(each.value, "encrypted", true)
  kms_key_id = lookup(each.value, "kms_key_id", var.default_kms_key_id)

  performance_mode = lookup(each.value, "performance_mode", "generalPurpose")
  throughput_mode  = lookup(each.value, "throughput_mode", "elastic")

  dynamic "provisioned_throughput_in_mibps" {
    for_each = lookup(each.value, "throughput_mode", "elastic") == "provisioned" ? [lookup(each.value, "provisioned_throughput_in_mibps", 0)] : []
    content {
      value = provisioned_throughput_in_mibps.value
    }
  }

  dynamic "lifecycle_policy" {
    for_each = lookup(each.value, "lifecycle_policies", [])
    content {
      transition_to_ia                    = lookup(lifecycle_policy.value, "transition_to_ia", null)
      transition_to_primary_storage_class = lookup(lifecycle_policy.value, "transition_to_primary_storage_class", null)
      transition_to_archive               = lookup(lifecycle_policy.value, "transition_to_archive", null)
    }
  }

  dynamic "protection" {
    for_each = lookup(each.value, "protection", {}) != {} ? [lookup(each.value, "protection", {})] : []
    content {
      replication_overwrite = lookup(protection.value, "replication_overwrite", "ENABLED")
    }
  }

  tags = merge(
    {
      Name = lookup(each.value, "name", "${var.project_name}-${var.env}-${each.key}")
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )
}

########################################
# EFS Mount Targets
########################################

resource "aws_efs_mount_target" "this" {
  for_each = var.mount_targets

  file_system_id  = aws_efs_file_system.this[each.value.file_system_key].id
  subnet_id       = each.value.subnet_id
  ip_address      = lookup(each.value, "ip_address", null)
  ip_address_type = lookup(each.value, "ip_address_type", "IPV4_ONLY")

  security_groups = try(
    [aws_security_group.efs[each.value.file_system_key].id],
    each.value.security_group_ids
  )

  depends_on = [aws_efs_file_system.this]
}

########################################
# EFS Access Points
########################################

resource "aws_efs_access_point" "this" {
  for_each = var.access_points

  file_system_id = aws_efs_file_system.this[each.value.file_system_key].id

  posix_user {
    gid            = lookup(each.value, "posix_user", {}).gid
    uid            = lookup(each.value, "posix_user", {}).uid
    secondary_gids = lookup(each.value, "posix_user", {}).secondary_gids
  }

  root_directory {
    path = lookup(each.value.root_directory, "path", "/")
    creation_info {
      owner_gid   = lookup(each.value.root_directory.creation_info, "owner_gid", null)
      owner_uid   = lookup(each.value.root_directory.creation_info, "owner_uid", null)
      permissions = lookup(each.value.root_directory.creation_info, "permissions", null)
    }
  }

  tags = merge(
    {
      Name = lookup(each.value, "name", "${var.project_name}-${var.env}-${each.key}-ap")
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )
}
