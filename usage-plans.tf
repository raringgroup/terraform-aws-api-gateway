## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
## ----------------------------------------------------------------------------
##
##  usage-plans.tf
##
##  API keys, usage plans and usage plan keys.
## ----------------------------------------------------------------------------

resource "aws_api_gateway_api_key" "this" {
  for_each = module.context.enabled ? var.api_keys : {}

  name        = each.key
  description = each.value.description
  enabled     = each.value.enabled
  customer_id = each.value.customer_id
  value       = each.value.value
  tags        = module.context.tags
}

resource "aws_api_gateway_usage_plan" "this" {
  for_each = module.context.enabled ? var.usage_plans : {}

  name         = each.key
  description  = each.value.description
  product_code = each.value.product_code
  tags         = module.context.tags

  dynamic "api_stages" {
    for_each = each.value.api_stages
    content {
      api_id = local.api_id
      stage  = aws_api_gateway_stage.this[api_stages.value.stage_key].stage_name

      dynamic "throttle" {
        for_each = api_stages.value.throttle
        content {
          path        = throttle.value.path
          burst_limit = throttle.value.burst_limit
          rate_limit  = throttle.value.rate_limit
        }
      }
    }
  }

  dynamic "quota_settings" {
    for_each = each.value.quota_settings == null ? [] : [each.value.quota_settings]
    content {
      limit  = quota_settings.value.limit
      offset = quota_settings.value.offset
      period = quota_settings.value.period
    }
  }

  dynamic "throttle_settings" {
    for_each = each.value.throttle_settings == null ? [] : [each.value.throttle_settings]
    content {
      burst_limit = throttle_settings.value.burst_limit
      rate_limit  = throttle_settings.value.rate_limit
    }
  }
}

resource "aws_api_gateway_usage_plan_key" "this" {
  for_each = module.context.enabled ? var.usage_plan_keys : {}

  usage_plan_id = aws_api_gateway_usage_plan.this[each.value.usage_plan_key].id
  key_id        = aws_api_gateway_api_key.this[each.value.api_key_key].id
  key_type      = each.value.key_type
}
