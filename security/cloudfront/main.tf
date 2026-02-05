########################################
# CloudFront Cache Policies
########################################

data "aws_cloudfront_cache_policy" "caching_custom" {
  name = "UseOriginCacheControlHeaders-QueryStrings"
}

data "aws_cloudfront_origin_request_policy" "origin_request_all_viewer" {
  name = "Managed-AllViewer"
}

data "aws_cloudfront_cache_policy" "static_optimized" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_response_headers_policy" "simple_cors" {
  name = "Managed-SimpleCORS"
}

########################################
# CloudFront VPC Origins
########################################

resource "aws_cloudfront_vpc_origin" "this" {
  for_each = var.vpc_origins

  vpc_origin_endpoint_config {
    name = each.value.name
    arn  = each.value.arn

    http_port  = lookup(each.value, "http_port", 80)
    https_port = lookup(each.value, "https_port", 443)

    origin_protocol_policy = "match-viewer"

    origin_ssl_protocols {
      items    = lookup(each.value, "origin_ssl_protocols", ["TLSv1.2"])
      quantity = 1
    }
  }

  tags = merge(
    {
      Name = "${var.project_name}-${var.env}-vpc-origin-${each.key}"
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )
}

########################################
# CloudFront Distributions
########################################

resource "aws_cloudfront_distribution" "this" {
  for_each = var.distributions

  enabled = lookup(each.value, "enabled", true)

  comment = lookup(each.value, "comment", "${var.project_name} ${var.env} - ${each.key}")

  is_ipv6_enabled = lookup(each.value, "is_ipv6_enabled", false)
  http_version    = lookup(each.value, "http_version", "http2and3")
  price_class     = lookup(each.value, "price_class", "PriceClass_200")

  aliases = lookup(each.value, "aliases", [])

  # Origins
  dynamic "origin" {
    for_each = each.value.origins
    content {
      domain_name = origin.value.domain_name
      origin_id   = origin.value.origin_id

      custom_origin_config {
        http_port              = lookup(origin.value, "http_port", 80)
        https_port             = lookup(origin.value, "https_port", 443)
        origin_protocol_policy = "http-only"
        origin_ssl_protocols {
          items    = lookup(origin.value, "origin_ssl_protocols", ["TLSv1.2"])
          quantity = 1
        }
      }

      # VPC Origin reference
      dynamic "vpc_origin_config" {
        for_each = lookup(origin.value, "vpc_origin_key", null) != null ? [true] : []
        content {
          vpc_origin_id = aws_cloudfront_vpc_origin.this[lookup(origin.value, "vpc_origin_key")].id
        }
      }

      custom_header {
        name  = "Origin-Access-Control-Allow-Origin"
        value = "*"
      }
    }
  }

  # Default cache behavior
  default_cache_behavior {
    target_origin_id = each.value.default_origin_id

    viewer_protocol_policy = lookup(each.value, "viewer_protocol_policy", "allow-all")

    allowed_methods = lookup(each.value, "allowed_methods", ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"])

    cached_methods = lookup(each.value, "cached_methods", ["GET", "HEAD"])

    compress = lookup(each.value, "compress", true)

    cache_policy_id            = lookup(each.value, "cache_policy_id", data.aws_cloudfront_cache_policy.caching_custom.id)
    origin_request_policy_id   = lookup(each.value, "origin_request_policy_id", data.aws_cloudfront_origin_request_policy.origin_request_all_viewer.id)
    response_headers_policy_id = lookup(each.value, "response_headers_policy_id", data.aws_cloudfront_response_headers_policy.simple_cors.id)
  }

  # Ordered cache behaviors
  dynamic "ordered_cache_behavior" {
    for_each = lookup(each.value, "ordered_cache_behaviors", [])
    content {
      path_pattern     = ordered_cache_behavior.value.path_pattern
      target_origin_id = ordered_cache_behavior.value.target_origin_id

      viewer_protocol_policy = lookup(each.value, "viewer_protocol_policy", "allow-all")

      allowed_methods = lookup(each.value, "allowed_methods", ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"])

      cached_methods = lookup(each.value, "cached_methods", ["GET", "HEAD"])

      compress = lookup(each.value, "compress", true)

      cache_policy_id            = lookup(ordered_cache_behavior.value, "cache_policy_id", data.aws_cloudfront_cache_policy.caching_custom.id)
      origin_request_policy_id   = lookup(ordered_cache_behavior.value, "origin_request_policy_id", data.aws_cloudfront_origin_request_policy.origin_request_all_viewer.id)
      response_headers_policy_id = lookup(ordered_cache_behavior.value, "response_headers_policy_id", data.aws_cloudfront_response_headers_policy.simple_cors.id)
    }
  }

  # Geo restrictions
  dynamic "restrictions" {
    for_each = lookup(each.value, "geo_restriction", {}) != {} ? [true] : []
    content {
      geo_restriction {
        restriction_type = geo_restriction.value.restriction_type

        dynamic "locations" {
          for_each = lookup(geo_restriction.value, "countries", null) != null ? [true] : []
          content {
            countries = geo_restriction.value.countries
          }
        }
      }
    }
  }

  # Viewer certificate
  dynamic "viewer_certificate" {
    for_each = lookup(each.value, "acm_certificate_arn", null) != null ? [true] : []
    content {
      acm_certificate_arn      = each.value.acm_certificate_arn
      ssl_support_method       = "sni-only"
      minimum_protocol_version = "TLSv1.2_2021"
    }
  }

  # Web ACL
  web_acl_id = var.web_acl_id

  # Tags
  tags = merge(
    {
      Name = "${var.project_name}-${var.env}-${each.key}"
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )
}
