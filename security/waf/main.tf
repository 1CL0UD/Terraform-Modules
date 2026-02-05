########################################
# WAF Web ACL (CloudFront Scope)
########################################

resource "aws_wafv2_web_acl" "this" {
  name        = "${var.project_name}-${var.env}-waf"
  scope       = "CLOUDFRONT"
  description = "WAF for ${var.project_name} ${var.env} environment"

  default_action {
    allow {}
  }

  # Visibility Config
  visibility_config {
    cloudwatch_metrics_enabled = var.cloudwatch_metrics_enabled
    metric_name                = "${var.project_name}-${var.env}-waf"
    sampled_requests_enabled   = var.sampled_requests_enabled
  }

  # AWS Managed Rules
  dynamic "rule" {
    for_each = var.managed_rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = lookup(rule.value, "managed_rule_name", rule.value.name)
          vendor_name = "AWS"

          # Rule action overrides
          dynamic "rule_action_override" {
            for_each = lookup(rule.value, "rule_action_overrides", [])
            content {
              name = rule_action_override.value.name

              action_to_use {
                dynamic "block" {
                  for_each = lookup(rule_action_override.value, "action", "block") == "block" ? [true] : []
                  content {}
                }
                dynamic "count" {
                  for_each = lookup(rule_action_override.value, "action", "count") == "count" ? [true] : []
                  content {}
                }
                dynamic "allow" {
                  for_each = lookup(rule_action_override.value, "action", "allow") == "allow" ? [true] : []
                  content {}
                }
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = lookup(rule.value, "cloudwatch_metrics_enabled", true)
        metric_name                = rule.value.name
        sampled_requests_enabled   = lookup(rule.value, "sampled_requests_enabled", true)
      }
    }
  }

  # Rate-based rules
  dynamic "rule" {
    for_each = var.rate_based_rules
    content {
      name     = rate_based_rule.value.name
      priority = rate_based_rule.value.priority

      action {
        block {}
      }

      statement {
        rate_based_statement {
          limit              = rate_based_rule.value.limit
          aggregate_key_type = lookup(rate_based_rule.value, "aggregate_key_type", "IP")
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = lookup(rate_based_rule.value, "cloudwatch_metrics_enabled", true)
        metric_name                = rate_based_rule.value.name
        sampled_requests_enabled   = lookup(rate_based_rule.value, "sampled_requests_enabled", true)
      }
    }
  }

  # Custom rules
  dynamic "rule" {
    for_each = var.custom_rules
    content {
      name     = custom_rule.value.name
      priority = custom_rule.value.priority

      action {
        dynamic "block" {
          for_each = lookup(custom_rule.value, "action", "block") == "block" ? [true] : []
          content {}
        }
        dynamic "allow" {
          for_each = lookup(custom_rule.value, "action", "allow") == "allow" ? [true] : []
          content {}
        }
        dynamic "count" {
          for_each = lookup(custom_rule.value, "action", "count") == "count" ? [true] : []
          content {}
        }
      }

      statement {
        # Build statement based on configuration
        dynamic "and_statement" {
          for_each = lookup(custom_rule.value, "and_statement", []) != [] ? [true] : []
          content {
            dynamic "statement" {
              for_each = lookup(custom_rule.value, "and_statement", [])
              content {
                # This is a simplified version - full implementation would support all WAF statement types
                dynamic "label_match_statement" {
                  for_each = lookup(statement.value, "label_match_statement", {}) != {} ? [true] : []
                  content {
                    scope = lookup(statement.value.label_match_statement, "scope", "LABEL")
                    key   = statement.value.label_match_statement.key
                  }
                }

                dynamic "not_statement" {
                  for_each = lookup(statement.value, "not_statement", {}) != {} ? [true] : []
                  content {
                    dynamic "statement" {
                      for_each = [statement.value.not_statement]
                      content {
                        dynamic "byte_match_statement" {
                          for_each = lookup(statement.value.not_statement, "byte_match_statement", {}) != {} ? [true] : []
                          content {
                            search_string         = statement.value.not_statement.byte_match_statement.search_string
                            positional_constraint = statement.value.not_statement.byte_match_statement.positional_constraint

                            field_to_match {
                              dynamic "uri_path" {
                                for_each = lookup(statement.value.not_statement.byte_match_statement, "field_type", "uri_path") == "uri_path" ? [true] : []
                                content {}
                              }
                              dynamic "query_string" {
                                for_each = lookup(statement.value.not_statement.byte_match_statement, "field_type", "query_string") == "query_string" ? [true] : []
                                content {}
                              }
                            }

                            text_transformation {
                              priority = lookup(statement.value.not_statement.byte_match_statement, "text_transformation_priority", 0)
                              type     = "NONE"
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = lookup(custom_rule.value, "cloudwatch_metrics_enabled", true)
        metric_name                = custom_rule.value.name
        sampled_requests_enabled   = lookup(custom_rule.value, "sampled_requests_enabled", true)
      }
    }
  }

  tags = var.default_tags
}
