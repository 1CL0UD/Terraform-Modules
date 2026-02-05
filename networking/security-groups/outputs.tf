########################################
# Outputs
########################################

output "security_groups" {
  description = "Map of security groups with id and name"
  value = {
    for k, v in aws_security_group.this : k => {
      id   = v.id
      arn  = v.arn
      name = v.name
    }
  }
}

output "security_group_ids" {
  description = "Map of security group names to IDs (for easy reference)"
  value = {
    for k, v in aws_security_group.this : k => v.id
  }
}

output "security_group_arns" {
  description = "Map of security group names to ARNs"
  value = {
    for k, v in aws_security_group.this : k => v.arn
  }
}
