########################################
# Security Group Outputs
########################################

output "security_group_ids" {
  description = "List of security group IDs"
  value       = [for sg in aws_security_group.this : sg.id]
}

output "security_group_arns" {
  description = "List of security group ARNs"
  value       = [for sg in aws_security_group.this : sg.arn]
}

output "security_group_names" {
  description = "List of security group names"
  value       = [for sg in aws_security_group.this : sg.name]
}

output "security_groups" {
  description = "Map of security groups"
  value = {
    for name, sg in aws_security_group.this : name => {
      id          = sg.id
      arn         = sg.arn
      name        = sg.name
      description = sg.description
      vpc_id      = sg.vpc_id
    }
  }
}
