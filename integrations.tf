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
##  integrations.tf
##
##  Integrations, integration responses, VPC links, authorizers, models, request validators and gateway responses.
## ----------------------------------------------------------------------------

## Integrations
## One integration per method, keyed like var.methods.
resource "aws_api_gateway_integration" "this" {
  for_each = module.context.enabled ? var.integrations : {}

  rest_api_id             = local.api_id
  resource_id             = local.method_resource_ids[each.key]
  http_method             = var.methods[each.key].http_method
  type                    = each.value.type
  uri                     = each.value.uri
  integration_http_method = each.value.integration_http_method
  integration_target      = each.value.integration_target
  connection_type         = each.value.vpc_link_key == null ? each.value.connection_type : "VPC_LINK"
  connection_id           = each.value.vpc_link_key == null ? each.value.connection_id : aws_api_gateway_vpc_link.this[each.value.vpc_link_key].id
  credentials             = each.value.credentials
  cache_key_parameters    = each.value.cache_key_parameters
  cache_namespace         = each.value.cache_namespace
  content_handling        = each.value.content_handling
  passthrough_behavior    = each.value.passthrough_behavior
  request_parameters      = each.value.request_parameters
  request_templates       = each.value.request_templates
  timeout_milliseconds    = each.value.timeout_milliseconds

  dynamic "tls_config" {
    for_each = each.value.tls_config == null ? [] : [each.value.tls_config]
    content {
      insecure_skip_verification = tls_config.value.insecure_skip_verification
    }
  }

  depends_on = [aws_api_gateway_method.this]
}


## Integration Responses
resource "aws_api_gateway_integration_response" "this" {
  for_each = module.context.enabled ? var.integration_responses : {}

  rest_api_id         = local.api_id
  resource_id         = local.method_resource_ids[each.value.method_key]
  http_method         = var.methods[each.value.method_key].http_method
  status_code         = each.value.status_code
  selection_pattern   = each.value.selection_pattern
  content_handling    = each.value.content_handling
  response_parameters = each.value.response_parameters
  response_templates  = each.value.response_templates

  depends_on = [aws_api_gateway_integration.this, aws_api_gateway_method_response.this]
}


## VPC Links
resource "aws_api_gateway_vpc_link" "this" {
  for_each = module.context.enabled ? var.vpc_links : {}

  name        = "${module.context.id}-${each.key}"
  description = each.value.description
  target_arns = each.value.target_arns
  tags        = module.context.tags
}


## Authorizers
resource "aws_api_gateway_authorizer" "this" {
  for_each = module.context.enabled ? var.authorizers : {}

  rest_api_id                      = local.api_id
  name                             = each.key
  type                             = each.value.type
  authorizer_uri                   = each.value.authorizer_uri
  authorizer_credentials           = each.value.authorizer_credentials
  authorizer_result_ttl_in_seconds = each.value.authorizer_result_ttl_in_seconds
  identity_source                  = each.value.identity_source
  identity_validation_expression   = each.value.identity_validation_expression
  provider_arns                    = each.value.provider_arns
}


## Models
resource "aws_api_gateway_model" "this" {
  for_each = module.context.enabled ? var.models : {}

  rest_api_id  = local.api_id
  name         = each.key
  content_type = each.value.content_type
  schema       = each.value.schema
  description  = each.value.description
}


## Request Validators
resource "aws_api_gateway_request_validator" "this" {
  for_each = module.context.enabled ? var.request_validators : {}

  rest_api_id                 = local.api_id
  name                        = each.key
  validate_request_body       = each.value.validate_request_body
  validate_request_parameters = each.value.validate_request_parameters
}


## Gateway Responses
## The key of each entry is the response type, for example "DEFAULT_4XX" or "UNAUTHORIZED".
resource "aws_api_gateway_gateway_response" "this" {
  for_each = module.context.enabled ? var.gateway_responses : {}

  rest_api_id         = local.api_id
  response_type       = each.key
  status_code         = each.value.status_code
  response_parameters = each.value.response_parameters
  response_templates  = each.value.response_templates
}
