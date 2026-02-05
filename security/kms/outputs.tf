########################################
# KMS Key Outputs
########################################

output "key_ids" {
  description = "List of KMS key IDs"
  value       = [for key in aws_kms_key.this : key.id]
}

output "key_arns" {
  description = "List of KMS key ARNs"
  value       = [for key in aws_kms_key.this : key.arn]
}

output "keys" {
  description = "Map of KMS keys"
  value = {
    for key, kms in aws_kms_key.this : key => {
      id     = kms.id
      arn    = kms.arn
      key_id = kms.key_id
    }
  }
}

########################################
# KMS Alias Outputs
########################################

output "alias_arns" {
  description = "Map of KMS alias ARNs"
  value       = { for key, alias in aws_kms_alias.this : key => alias.arn }
}

output "alias_target_key_ids" {
  description = "Map of KMS alias target key IDs"
  value       = { for key, alias in aws_kms_alias.this : key => alias.target_key_id }
}
