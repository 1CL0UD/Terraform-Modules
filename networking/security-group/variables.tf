########################################
# Required Variables
########################################

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "env" {
  description = "Environment name (e.g., production, staging, dev)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

########################################
# Security Group Configuration
########################################

variable "security_groups" {
  description = "Map of security groups to create"
  type = map(object({
    name        = optional(string, null)
    description = optional(string, "")
    egress = optional(list(object({
      cidr_blocks      = optional(list(string), null)
      from_port        = optional(number, null)
      to_port          = optional(number, null)
      protocol         = optional(string, "-1")
      self             = optional(bool, false)
      security_groups  = optional(list(string), null)
      ipv6_cidr_blocks = optional(list(string), null)
      prefix_list_ids  = optional(list(string), null)
    })), [])
    ingress = list(object({
      description      = optional(string, "")
      cidr_blocks      = optional(list(string), null)
      from_port        = optional(number, null)
      to_port          = optional(number, null)
      protocol         = optional(string, null)
      self             = optional(bool, false)
      security_groups  = optional(list(string), null)
      ipv6_cidr_blocks = optional(list(string), null)
      prefix_list_ids  = optional(list(string), null)
    }))
    tags = optional(map(string), {})
  }))
  default = {
    default_sg = {
      description = "Default security group"
      ingress = [
        {
          description = "Allow all inbound"
          cidr_blocks = ["0.0.0.0/0"]
          from_port   = 0
          to_port     = 0
          protocol    = "-1"
        }
      ]
    }
  }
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
