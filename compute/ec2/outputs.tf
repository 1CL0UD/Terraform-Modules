output "instances" {
  description = "Map of EC2 instances created"
  value = {
    for k, v in aws_instance.this : k => {
      id         = v.id
      private_ip = v.private_ip
      public_ip  = v.public_ip
    }
  }
}

output "instance_ids_map" {
  description = "Map of instance names to IDs"
  value       = { for k, v in aws_instance.this : k => v.id }
}

output "ssm_role_name" {
  description = "Name of the SSM role"
  value       = aws_iam_role.ssm.name
}

output "ssm_profile_name" {
  description = "Name of the SSM instance profile"
  value       = aws_iam_instance_profile.ssm.name
}