########################################
# EC2 Instances
########################################

locals {
  # Flatten instances map based on count
  flattened_instances = flatten([
    for key, config in var.instances : [
      for i in range(config.count) : {
        key                                  = config.count > 1 ? "${key}-${i + 1}" : key
        ami                                  = config.ami
        instance_type                        = config.instance_type
        subnet_id                            = config.subnet_id
        associate_public_ip_address          = config.associate_public_ip_address
        
        # New IAM Logic
        ssm_enabled                          = try(config.ssm_enabled, false)
        iam_role_name                        = try(config.iam_role_name, null)
        iam_instance_profile                 = try(config.iam_instance_profile, null)

        vpc_security_group_ids               = try(config.vpc_security_group_ids, [])
        user_data                            = try(config.user_data, null)
        user_data_replace_on_change          = try(config.user_data_replace_on_change, false)
        monitoring                           = try(config.monitoring, false)
        instance_initiated_shutdown_behavior = try(config.instance_initiated_shutdown_behavior, "stop")
        disable_api_stop                     = try(config.disable_api_stop, false)
        disable_api_termination              = try(config.disable_api_termination, false)
        root_block_device                    = try(config.root_block_device, {})
        ebs_block_devices                    = try(config.ebs_block_devices, [])
        metadata_options                     = try(config.metadata_options, {})
        credit_specification                 = try(config.credit_specification, {})
        enclave_options                      = try(config.enclave_options, {})
        tags                                 = try(config.tags, {})
        ignore_changes                       = try(config.ignore_changes, [])
        create_before_destroy                = try(config.create_before_destroy, false)
      }
    ]
  ])

  # Convert back to map for for_each
  instances_map = {
    for instance in local.flattened_instances : instance.key => instance
  }
}

resource "aws_instance" "this" {
  for_each = local.instances_map

  ami                                  = each.value.ami
  instance_type                        = each.value.instance_type
  subnet_id                            = each.value.subnet_id
  associate_public_ip_address          = each.value.associate_public_ip_address
  
  # IAM Selection Logic
  # 1. If ssm_enabled, use mandatory ssm profile
  # 2. Else if iam_role_name, look up from module's custom profiles
  # 3. Else use explicit iam_instance_profile override
  iam_instance_profile = each.value.ssm_enabled ? aws_iam_instance_profile.ssm.name : (
    each.value.iam_role_name != null ? aws_iam_instance_profile.custom[each.value.iam_role_name].name : each.value.iam_instance_profile
  )
  
  vpc_security_group_ids = each.value.vpc_security_group_ids

  user_data                            = each.value.user_data
  user_data_replace_on_change          = each.value.user_data_replace_on_change
  monitoring                           = each.value.monitoring
  instance_initiated_shutdown_behavior = each.value.instance_initiated_shutdown_behavior
  disable_api_stop                     = each.value.disable_api_stop
  disable_api_termination              = each.value.disable_api_termination

  dynamic "root_block_device" {
    for_each = length(keys(each.value.root_block_device)) > 0 ? [each.value.root_block_device] : []
    content {
      volume_type           = try(root_block_device.value.volume_type, "gp3")
      volume_size           = try(root_block_device.value.volume_size, 100)
      iops                  = try(root_block_device.value.iops, null)
      throughput            = try(root_block_device.value.throughput, null)
      delete_on_termination = try(root_block_device.value.delete_on_termination, true)
      encrypted             = try(root_block_device.value.encrypted, false) 
      kms_key_id            = try(root_block_device.value.encrypted, false) == true ? try(root_block_device.value.kms_key_id, var.kms_key_id) : null
    }
  }

  dynamic "ebs_block_device" {
    for_each = each.value.ebs_block_devices
    content {
      device_name           = ebs_block_device.value.device_name
      volume_type           = try(ebs_block_device.value.volume_type, "gp3")
      volume_size           = try(ebs_block_device.value.volume_size, 100)
      iops                  = try(ebs_block_device.value.iops, null)
      throughput            = try(ebs_block_device.value.throughput, null)
      delete_on_termination = try(ebs_block_device.value.delete_on_termination, true)
      encrypted             = try(ebs_block_device.value.encrypted, false)
      kms_key_id            = try(ebs_block_device.value.encrypted, false) == true ? try(ebs_block_device.value.kms_key_id, var.kms_key_id) : null
    }
  }

  dynamic "metadata_options" {
    for_each = length(keys(each.value.metadata_options)) > 0 ? [each.value.metadata_options] : []
    content {
      http_endpoint               = try(metadata_options.value.http_endpoint, "enabled")
      http_tokens                 = try(metadata_options.value.http_tokens, "optional")
      http_put_response_hop_limit = try(metadata_options.value.http_put_response_hop_limit, 1)
      http_protocol_ipv6          = try(metadata_options.value.http_protocol_ipv6, "disabled")
    }
  }

  dynamic "credit_specification" {
    for_each = length(keys(each.value.credit_specification)) > 0 ? [each.value.credit_specification] : []
    content {
      cpu_credits = try(credit_specification.value.cpu_credits, "standard")
    }
  }

  dynamic "enclave_options" {
    for_each = length(keys(each.value.enclave_options)) > 0 ? [each.value.enclave_options] : []
    content {
      enabled = try(enclave_options.value.enabled, false)
    }
  }

  tags = merge(
    {
      Name = "${each.key}"
    },
    var.default_tags,
    each.value.tags
  )
}