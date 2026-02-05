########################################
# EFS File System Outputs
########################################

output "file_system_ids" {
  description = "List of EFS file system IDs"
  value       = [for fs in aws_efs_file_system.this : fs.id]
}

output "file_system_arns" {
  description = "List of EFS file system ARNs"
  value       = [for fs in aws_efs_file_system.this : fs.arn]
}

output "file_system_dns_names" {
  description = "List of EFS file system DNS names"
  value       = { for key, fs in aws_efs_file_system.this : key => fs.dns_name }
}

output "file_systems" {
  description = "Map of EFS file systems"
  value = {
    for key, fs in aws_efs_file_system.this : key => {
      id       = fs.id
      arn      = fs.arn
      dns_name = fs.dns_name
    }
  }
}

########################################
# EFS Mount Target Outputs
########################################

output "mount_target_ids" {
  description = "List of EFS mount target IDs"
  value       = [for mt in aws_efs_mount_target.this : mt.id]
}

output "mount_target_dns_names" {
  description = "List of EFS mount target DNS names"
  value       = [for mt in aws_efs_mount_target.this : mt.dns_name]
}

output "mount_targets" {
  description = "Map of EFS mount targets"
  value = {
    for key, mt in aws_efs_mount_target.this : key => {
      id             = mt.id
      dns_name       = mt.dns_name
      file_system_id = mt.file_system_id
      subnet_id      = mt.subnet_id
      ip_address     = mt.ip_address
    }
  }
}

########################################
# EFS Access Point Outputs
########################################

output "access_point_ids" {
  description = "List of EFS access point IDs"
  value       = [for ap in aws_efs_access_point.this : ap.id]
}

output "access_point_arns" {
  description = "List of EFS access point ARNs"
  value       = [for ap in aws_efs_access_point.this : ap.arn]
}

output "access_points" {
  description = "Map of EFS access points"
  value = {
    for key, ap in aws_efs_access_point.this : key => {
      id             = ap.id
      arn            = ap.arn
      file_system_id = ap.file_system_id
    }
  }
}

########################################
# Security Group Outputs
########################################

output "security_group_ids" {
  description = "List of EFS security group IDs"
  value       = [for sg in aws_security_group.this : sg.id]
}

output "security_group_arns" {
  description = "List of EFS security group ARNs"
  value       = [for sg in aws_security_group.this : sg.arn]
}
