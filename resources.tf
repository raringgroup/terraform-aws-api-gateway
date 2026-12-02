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
##  resources.tf
##
##  Resource paths (three levels) and methods.
## ----------------------------------------------------------------------------

## Level 1 resources sit directly under the root of the API.
resource "aws_api_gateway_resource" "level1" {
  for_each = module.context.enabled ? var.resources : {}

  rest_api_id = local.api_id
  parent_id   = local.root_resource_id
  path_part   = each.value.path_part
}

## Level 2 resources sit under a level 1 resource.
resource "aws_api_gateway_resource" "level2" {
  for_each = module.context.enabled ? var.child_resources : {}

  rest_api_id = local.api_id
  parent_id   = aws_api_gateway_resource.level1[each.value.parent_key].id
  path_part   = each.value.path_part
}

## Level 3 resources sit under a level 2 resource.
resource "aws_api_gateway_resource" "level3" {
  for_each = module.context.enabled ? var.grandchild_resources : {}

  rest_api_id = local.api_id
  parent_id   = aws_api_gateway_resource.level2[each.value.parent_key].id
  path_part   = each.value.path_part
}

locals {
  resource_ids = merge(
    { for k, v in aws_api_gateway_resource.level1 : k => v.id },
    { for k, v in aws_api_gateway_resource.level2 : k => v.id },
    { for k, v in aws_api_gateway_resource.level3 : k => v.id },
  )

  # Resource id of every method, keyed like var.methods. A null resource_key means the root resource.
  method_resource_ids = {
    for k, m in var.methods : k => m.resource_key == null ? local.root_resource_id : local.resource_ids[m.resource_key]
  }
}


## Methods
resource "aws_api_gateway_method" "this" {
  for_each = module.context.enabled ? var.methods : {}

  rest_api_id          = local.api_id
  resource_id          = local.method_resource_ids[each.key]
  http_method          = each.value.http_method
  authorization        = each.value.authorization
  authorizer_id        = each.value.authorizer_key == null ? null : aws_api_gateway_authorizer.this[each.value.authorizer_key].id
  authorization_scopes = each.value.authorization_scopes
  api_key_required     = each.value.api_key_required
  operation_name       = each.value.operation_name
  request_models       = each.value.request_models
  request_parameters   = each.value.request_parameters
  request_validator_id = each.value.request_validator_key == null ? null : aws_api_gateway_request_validator.this[each.value.request_validator_key].id

  depends_on = [aws_api_gateway_model.this]
}


## Method Responses
resource "aws_api_gateway_method_response" "this" {
  for_each = module.context.enabled ? var.method_responses : {}

  rest_api_id         = local.api_id
  resource_id         = local.method_resource_ids[each.value.method_key]
  http_method         = var.methods[each.value.method_key].http_method
  status_code         = each.value.status_code
  response_models     = each.value.response_models
  response_parameters = each.value.response_parameters

  depends_on = [aws_api_gateway_method.this, aws_api_gateway_model.this]
}
