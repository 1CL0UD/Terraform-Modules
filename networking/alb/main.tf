resource "aws_lb" "this" {
  name               = "${var.project_name}-internal-alb"
  internal           = true
  load_balancer_type = "application"
  subnets            = var.subnet_ids
  security_groups    = var.security_group_ids
  idle_timeout       = var.idle_timeout

  dynamic "access_logs" {
    for_each = var.access_logs_enabled && var.access_logs_bucket != null ? [1] : []
    content {
      bucket  = var.access_logs_bucket
      prefix  = var.access_logs_prefix
      enabled = var.access_logs_enabled
    }
  }

  tags = merge(
    var.default_tags,
    {
      Name = "${var.project_name}-internal-alb"
    }
  )
}

# ---------------------------------------------------------------------------------------------------------------------
# TARGET GROUPS
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_lb_target_group" "this" {
  for_each = var.target_groups

  name     = "${var.project_name}-${each.key}-tg"
  port     = each.value.port
  protocol = each.value.protocol
  vpc_id   = var.vpc_id

  health_check {
    path                = each.value.path
    protocol            = each.value.protocol
    matcher             = each.value.matcher
    interval            = each.value.interval
    timeout             = each.value.timeout
    healthy_threshold   = each.value.healthy_threshold
    unhealthy_threshold = each.value.unhealthy_threshold
  }

  tags = merge(
    var.default_tags,
    {
      Name = "${var.project_name}-${each.key}-tg"
    }
  )
}

# ---------------------------------------------------------------------------------------------------------------------
# ATTACHMENTS
# ---------------------------------------------------------------------------------------------------------------------

locals {
  attachments = flatten([
    for tg_key, instance_ids in var.target_group_attachments : [
      for instance_id in instance_ids : {
        tg_key      = tg_key
        instance_id = instance_id
        port        = var.target_groups[tg_key].port
      }
    ]
  ])
}

resource "aws_lb_target_group_attachment" "this" {
  for_each = {
    for att in local.attachments : "${att.tg_key}-${att.instance_id}" => att
  }

  target_group_arn = aws_lb_target_group.this[each.value.tg_key].arn
  target_id        = each.value.instance_id
  port             = each.value.port
}

# ---------------------------------------------------------------------------------------------------------------------
# LISTENERS
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_lb_listener" "this" {
  for_each = var.listeners

  load_balancer_arn = aws_lb.this.arn
  port              = each.value.port
  protocol          = each.value.protocol
  
  # Only set for HTTPS/TLS
  certificate_arn   = each.value.protocol == "HTTPS" || each.value.protocol == "TLS" ? coalesce(each.value.certificate_arn, var.certificate_arn) : null
  ssl_policy        = each.value.protocol == "HTTPS" || each.value.protocol == "TLS" ? each.value.ssl_policy : null

  default_action {
    type             = try(each.value.default_action.type, "fixed-response")
    target_group_arn = try(each.value.default_action.type, "") == "forward" ? aws_lb_target_group.this[each.value.default_action.target_group_key].arn : null

    dynamic "fixed_response" {
      for_each = try(each.value.default_action.type, "fixed-response") == "fixed-response" ? [1] : []
      content {
        content_type = try(each.value.default_action.content_type, "text/plain")
        message_body = try(each.value.default_action.message_body, "Not Found")
        status_code  = try(each.value.default_action.status_code, "404")
      }
    }
  }

  tags = var.default_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# LISTENER RULES
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_lb_listener_rule" "this" {
  for_each = var.rules

  listener_arn = aws_lb_listener.this[each.value.listener_key].arn
  priority     = each.value.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.value.target_group_key].arn
  }

  # Transform block logic
  # We construct transforms dynamically when specified in var.transforms matching the rule key
  dynamic "transform" {
    for_each = contains(keys(var.transforms), each.key) ? [var.transforms[each.key]] : []
    content {
      type = transform.value.type

      dynamic "url_rewrite_config" {
        for_each = transform.value.url_rewrite_config != null ? [transform.value.url_rewrite_config] : []
        content {
          rewrite {
            regex = url_rewrite_config.value.rewrite.regex
            replace = url_rewrite_config.value.rewrite.replace
          }
        }
      }

      dynamic "host_header_rewrite_config" {
        for_each = transform.value.host_header_rewrite_config != null ? [transform.value.host_header_rewrite_config] : []
        content {
          rewrite {
            regex = host_header_rewrite_config.value.rewrite.regex
            replace = host_header_rewrite_config.value.rewrite.replace
          }
        }
      }
    }
  }

  # Condition block logic
  # We construct conditions dynamically. At least one must be provided.

  dynamic "condition" {
    for_each = each.value.host_headers != null ? [1] : []
    content {
      host_header {
        values = each.value.host_headers
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.path_patterns != null ? [1] : []
    content {
      path_pattern {
        values = each.value.path_patterns
      }
    }
  }

  tags = var.default_tags
}