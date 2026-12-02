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
##  examples/complete/main.tf
##
##  A REST API with a mock and an HTTP proxy integration, a request validator and model, a gateway response, a stage with access logs, throttling and a usage plan. The custom domain is off.
## ----------------------------------------------------------------------------

module "api_gateway" {
  source  = "../.."
  context = module.context.self

  rest_api = {
    description    = "Example REST API"
    endpoint_types = ["REGIONAL"]
  }
  rest_api_policy = null
  rest_api_put    = null

  resources = {
    pets = { path_part = "pets" }
  }
  child_resources = {
    pet = { parent_key = "pets", path_part = "{petId}" }
  }
  grandchild_resources = {}

  models = {
    Pet = {
      content_type = "application/json"
      schema = jsonencode({
        "$schema" = "http://json-schema.org/draft-04/schema#"
        title     = "Pet"
        type      = "object"
        required  = ["name"]
        properties = {
          name = { type = "string" }
        }
      })
    }
  }
  request_validators = {
    body = { validate_request_body = true, validate_request_parameters = false }
  }
  authorizers = {}

  methods = {
    list_pets = { http_method = "GET", resource_key = "pets" }
    create_pet = {
      http_method           = "POST"
      resource_key          = "pets"
      request_models        = { "application/json" = "Pet" }
      request_validator_key = "body"
    }
    get_pet = {
      http_method        = "GET"
      resource_key       = "pet"
      request_parameters = { "method.request.path.petId" = true }
    }
  }
  method_responses = {
    list_pets_200 = { method_key = "list_pets", status_code = "200" }
  }
  integrations = {
    list_pets = {
      type              = "MOCK"
      request_templates = { "application/json" = jsonencode({ statusCode = 200 }) }
    }
    create_pet = {
      type                    = "HTTP_PROXY"
      uri                     = "https://example.com/pets"
      integration_http_method = "POST"
    }
    get_pet = {
      type                    = "HTTP_PROXY"
      uri                     = "https://example.com/pets/{petId}"
      integration_http_method = "GET"
      request_parameters      = { "integration.request.path.petId" = "method.request.path.petId" }
    }
  }
  integration_responses = {
    list_pets_200 = {
      method_key         = "list_pets"
      status_code        = "200"
      response_templates = { "application/json" = jsonencode({ pets = [] }) }
    }
  }
  vpc_links = {}

  gateway_responses = {
    DEFAULT_4XX = {
      response_templates = { "application/json" = "{\"message\":$context.error.messageString}" }
    }
  }

  documentation_parts    = {}
  documentation_versions = {}
  client_certificates    = {}

  deployment_description = "Example deployment"
  deployment_variables   = {}
  stages = {
    dev = {
      access_log_format = "$context.requestId $context.identity.sourceIp $context.httpMethod $context.path $context.status"
    }
  }
  access_log_retention_in_days = 7
  method_settings = {
    all = {
      stage_key   = "dev"
      method_path = "*/*"
      settings = {
        metrics_enabled        = true
        throttling_burst_limit = 50
        throttling_rate_limit  = 25
      }
    }
  }
  account = null

  api_keys = {
    example = { description = "Example key" }
  }
  usage_plans = {
    example = {
      api_stages        = [{ stage_key = "dev" }]
      quota_settings    = { limit = 1000, period = "DAY" }
      throttle_settings = { burst_limit = 20, rate_limit = 10 }
    }
  }
  usage_plan_keys = {
    example = { usage_plan_key = "example", api_key_key = "example" }
  }

  domain                          = null
  base_path_mappings              = {}
  domain_name_access_associations = {}
}
