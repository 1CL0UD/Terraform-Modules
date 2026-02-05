########################################
# Required Variables
########################################

variable "vpc_id" {
  description = "VPC ID where the security groups will be created"
  type        = string
}

########################################
# Security Group Configuration
########################################

variable "security_groups" {
  description = "Map of security groups to create"
  type = map(object({
    name               = optional(string, null)
    description        = optional(string, "")
    egress_cidr_blocks = optional(list(string), ["0.0.0.0/0"])
    egress_from_port   = optional(number, 0)
    egress_to_port     = optional(number, 0)
    egress_protocol    = optional(string, "-1")
    ingress_rules = optional(list(object({
      description      = optional(string, null)
      from_port        = number
      to_port          = number
      protocol         = string
      cidr_blocks      = optional(list(string), null)
      ipv6_cidr_blocks = optional(list(string), null)
      prefix_list_ids  = optional(list(string), null)
      security_groups  = optional(list(string), null)
      self             = optional(bool, false)
    })), [])
    tags = optional(map(string), {})
  }))
  default = {}
}

########################################
# Common Configuration
########################################

variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default = {
    Terraform = "true"
  }
}
