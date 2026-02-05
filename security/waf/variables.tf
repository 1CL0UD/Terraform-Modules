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

########################################
# WAF Configuration
########################################

variable "cloudwatch_metrics_enabled" {
  description = "Enable CloudWatch metrics for WAF"
  type        = bool
  default     = true
}

variable "sampled_requests_enabled" {
  description = "Enable sampled requests for WAF"
  type        = bool
  default     = true
}

########################################
# AWS Managed Rules
########################################

variable "managed_rules" {
  description = "Map of AWS managed rules to include"
  type = map(object({
    name                       = string
    priority                   = number
    managed_rule_name          = optional(string, null)
    cloudwatch_metrics_enabled = optional(bool, true)
    sampled_requests_enabled   = optional(bool, true)
    rule_action_overrides = optional(list(object({
      name   = string
      action = string
    })), [])
  }))
  default = {
    amazon_ip_reputation = {
      name     = "AWS-AWSManagedRulesAmazonIpReputationList"
      priority = 0
      rule_action_overrides = [
        {
          name   = "AWSManagedIPDDoSList"
          action = "block"
        }
      ]
    }
    anonymous_ip = {
      name     = "AWS-AWSManagedRulesAnonymousIpList"
      priority = 1
    }
    common_rule_set = {
      name     = "AWS-AWSManagedRulesCommonRuleSet"
      priority = 4
      rule_action_overrides = [
        {
          name   = "SizeRestrictions_BODY"
          action = "count"
        }
      ]
    }
    known_bad_inputs = {
      name     = "AWS-AWSManagedRulesKnownBadInputsRuleSet"
      priority = 5
    }
    php_rule_set = {
      name     = "AWS-AWSManagedRulesPHPRuleSet"
      priority = 6
    }
    sqli_rule_set = {
      name     = "AWS-AWSManagedRulesSQLiRuleSet"
      priority = 7
      rule_action_overrides = [
        {
          name   = "SQLi_BODY"
          action = "count"
        },
        {
          name   = "SQLiExtendedPatterns_QUERYARGUMENTS"
          action = "block"
        },
        {
          name   = "SQLi_COOKIE"
          action = "block"
        },
        {
          name   = "SQLi_QUERYARGUMENTS"
          action = "block"
        },
        {
          name   = "SQLi_URIPATH"
          action = "block"
        }
      ]
    }
  }
}

########################################
# Rate-based Rules
########################################

variable "rate_based_rules" {
  description = "Map of rate-based rules"
  type = map(object({
    name                       = string
    priority                   = number
    limit                      = number
    aggregate_key_type         = optional(string, "IP")
    cloudwatch_metrics_enabled = optional(bool, true)
    sampled_requests_enabled   = optional(bool, true)
  }))
  default = {
    rate_limit = {
      name     = "RateControlRule"
      priority = 3
      limit    = 800
    }
  }
}

########################################
# Custom Rules
########################################

variable "custom_rules" {
  description = "Map of custom rules"
  type = map(object({
    name                       = string
    priority                   = number
    action                     = string
    and_statement              = optional(list(any), [])
    cloudwatch_metrics_enabled = optional(bool, true)
    sampled_requests_enabled   = optional(bool, true)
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
