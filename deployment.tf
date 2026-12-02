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
##  deployment.tf
##
##  Deployment, stages, method settings, client certificates, access logs and documentation.
## ----------------------------------------------------------------------------

## Documentation
resource "aws_api_gateway_documentation_part" "this" {
  for_each = module.context.enabled ? var.documentation_parts : {}

  rest_api_id = local.api_id
  properties  = each.value.properties

  location {
    type        = each.value.location.type
    method      = each.value.location.method
    name        = each.value.location.name
    path        = each.value.location.path
    status_code = each.value.location.status_code
  }
}

resource "aws_api_gateway_documentation_version" "this" {
  for_each = module.context.enabled ? var.documentation_versions : {}

  rest_api_id = local.api_id
  version     = each.key
  description = each.value.description

  depends_on = [aws_api_gateway_documentation_part.this]
}


## Client Certificates
resource "aws_api_gateway_client_certificate" "this" {
  for_each = module.context.enabled ? var.client_certificates : {}

  description = each.value.description
  tags        = module.context.tags
}


## Deployment
## Redeploys whenever a resource, method, integration, authorizer, model, validator or gateway response changes.
resource "aws_api_gateway_deployment" "this" {
  count = module.context.enabled ? 1 : 0

  rest_api_id = local.api_id
  description = var.deployment_description
  variables   = var.deployment_variables

  triggers = {
    redeployment = sha1(jsonencode([
      var.rest_api.body,
      var.rest_api_policy,
      var.rest_api_put,
      aws_api_gateway_resource.level1,
      aws_api_gateway_resource.level2,
      aws_api_gateway_resource.level3,
      aws_api_gateway_method.this,
      aws_api_gateway_method_response.this,
      aws_api_gateway_integration.this,
      aws_api_gateway_integration_response.this,
      aws_api_gateway_authorizer.this,
      aws_api_gateway_model.this,
      aws_api_gateway_request_validator.this,
      aws_api_gateway_gateway_response.this,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    aws_api_gateway_rest_api_policy.this,
    aws_api_gateway_rest_api_put.this,
    aws_api_gateway_integration.this,
    aws_api_gateway_integration_response.this,
  ]
}


## Stages
locals {
  stages_with_logs = { for k, v in var.stages : k => v if v.access_log_format != null }
}

resource "aws_cloudwatch_log_group" "access" {
  for_each = module.context.enabled ? local.stages_with_logs : {}

  name              = "/aws/apigateway/${module.context.id}/${each.key}"
  retention_in_days = var.access_log_retention_in_days
  tags              = module.context.tags
}

resource "aws_api_gateway_stage" "this" {
  for_each = module.context.enabled ? var.stages : {}

  rest_api_id           = local.api_id
  stage_name            = each.key
  deployment_id         = one(aws_api_gateway_deployment.this[*].id)
  description           = each.value.description
  cache_cluster_enabled = each.value.cache_cluster_enabled
  cache_cluster_size    = each.value.cache_cluster_size
  client_certificate_id = each.value.client_certificate_key == null ? null : aws_api_gateway_client_certificate.this[each.value.client_certificate_key].id
  documentation_version = each.value.documentation_version_key == null ? null : aws_api_gateway_documentation_version.this[each.value.documentation_version_key].version
  variables             = each.value.variables
  xray_tracing_enabled  = each.value.xray_tracing_enabled
  tags                  = module.context.tags

  dynamic "access_log_settings" {
    for_each = each.value.access_log_format == null ? [] : [each.value.access_log_format]
    content {
      destination_arn = aws_cloudwatch_log_group.access[each.key].arn
      format          = access_log_settings.value
    }
  }

  dynamic "canary_settings" {
    for_each = each.value.canary_settings == null ? [] : [each.value.canary_settings]
    content {
      deployment_id            = coalesce(canary_settings.value.deployment_id, one(aws_api_gateway_deployment.this[*].id))
      percent_traffic          = canary_settings.value.percent_traffic
      stage_variable_overrides = canary_settings.value.stage_variable_overrides
      use_stage_cache          = canary_settings.value.use_stage_cache
    }
  }
}


## Method Settings
resource "aws_api_gateway_method_settings" "this" {
  for_each = module.context.enabled ? var.method_settings : {}

  rest_api_id = local.api_id
  stage_name  = aws_api_gateway_stage.this[each.value.stage_key].stage_name
  method_path = each.value.method_path

  settings {
    cache_data_encrypted                       = each.value.settings.cache_data_encrypted
    cache_ttl_in_seconds                       = each.value.settings.cache_ttl_in_seconds
    caching_enabled                            = each.value.settings.caching_enabled
    data_trace_enabled                         = each.value.settings.data_trace_enabled
    logging_level                              = each.value.settings.logging_level
    metrics_enabled                            = each.value.settings.metrics_enabled
    require_authorization_for_cache_control    = each.value.settings.require_authorization_for_cache_control
    throttling_burst_limit                     = each.value.settings.throttling_burst_limit
    throttling_rate_limit                      = each.value.settings.throttling_rate_limit
    unauthorized_cache_control_header_strategy = each.value.settings.unauthorized_cache_control_header_strategy
  }
}


## Account
## Regional setting: the CloudWatch role API Gateway uses to write logs. Create it once per account and region.
resource "aws_api_gateway_account" "this" {
  count = module.context.enabled && var.account != null ? 1 : 0

  cloudwatch_role_arn = var.account.cloudwatch_role_arn
}
