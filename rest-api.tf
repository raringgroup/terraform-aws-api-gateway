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
##  rest-api.tf
##
##  The REST API, its policy and the optional OpenAPI import (rest_api_put).
## ----------------------------------------------------------------------------

resource "aws_api_gateway_rest_api" "this" {
  count = module.context.enabled ? 1 : 0

  name                         = module.context.id
  description                  = var.rest_api.description
  api_key_source               = var.rest_api.api_key_source
  binary_media_types           = var.rest_api.binary_media_types
  body                         = var.rest_api.body
  disable_execute_api_endpoint = var.rest_api.disable_execute_api_endpoint
  fail_on_warnings             = var.rest_api.fail_on_warnings
  minimum_compression_size     = var.rest_api.minimum_compression_size
  parameters                   = var.rest_api.parameters
  put_rest_api_mode            = var.rest_api.put_rest_api_mode
  tags                         = module.context.tags

  endpoint_configuration {
    types            = var.rest_api.endpoint_types
    vpc_endpoint_ids = var.rest_api.vpc_endpoint_ids
    ip_address_type  = var.rest_api.ip_address_type
  }
}

locals {
  api_id           = one(aws_api_gateway_rest_api.this[*].id)
  root_resource_id = one(aws_api_gateway_rest_api.this[*].root_resource_id)
}

## Resource policy attached to the API.
resource "aws_api_gateway_rest_api_policy" "this" {
  count = module.context.enabled && var.rest_api_policy != null ? 1 : 0

  rest_api_id = local.api_id
  policy      = var.rest_api_policy
}

## Import an OpenAPI definition into the API. Do not combine with rest_api.body.
resource "aws_api_gateway_rest_api_put" "this" {
  count = module.context.enabled && var.rest_api_put != null ? 1 : 0

  rest_api_id      = local.api_id
  body             = var.rest_api_put.body
  fail_on_warnings = var.rest_api_put.fail_on_warnings
  parameters       = var.rest_api_put.parameters
  triggers         = var.rest_api_put.triggers
}
