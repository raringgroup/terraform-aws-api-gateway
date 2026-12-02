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
##  _variables.tf
##
##  Input variables. None has a default, so every input is passed explicitly.
## ----------------------------------------------------------------------------

## REST API
variable "rest_api" {
  type = object({
    description                  = optional(string)
    api_key_source               = optional(string)
    binary_media_types           = optional(list(string))
    body                         = optional(string)
    disable_execute_api_endpoint = optional(bool)
    fail_on_warnings             = optional(bool)
    minimum_compression_size     = optional(string)
    parameters                   = optional(map(string))
    put_rest_api_mode            = optional(string)
    endpoint_types               = optional(list(string), ["REGIONAL"])
    vpc_endpoint_ids             = optional(list(string))
    ip_address_type              = optional(string)
  })
  description = "The REST API. endpoint_types is REGIONAL, EDGE or PRIVATE; vpc_endpoint_ids applies to PRIVATE. body takes an OpenAPI definition (use rest_api_put to import one separately instead)"
}

variable "rest_api_policy" {
  type        = string
  description = "JSON resource policy for the API. Use null for none"
}

variable "rest_api_put" {
  type = object({
    body             = string
    fail_on_warnings = optional(bool)
    parameters       = optional(map(string))
    triggers         = optional(map(string))
  })
  description = "Import an OpenAPI definition into the API with aws_api_gateway_rest_api_put. Do not combine with rest_api.body. Use null to disable"
}


## Resources and Methods
variable "resources" {
  type = map(object({
    path_part = string
  }))
  description = "Level 1 resources directly under the API root, keyed by a name of your choice. Keys must be unique across resources, child_resources and grandchild_resources"
}

variable "child_resources" {
  type = map(object({
    parent_key = string
    path_part  = string
  }))
  description = "Level 2 resources. parent_key names an entry of resources"
}

variable "grandchild_resources" {
  type = map(object({
    parent_key = string
    path_part  = string
  }))
  description = "Level 3 resources. parent_key names an entry of child_resources"
}

variable "methods" {
  type = map(object({
    http_method           = string
    resource_key          = optional(string)
    authorization         = optional(string, "NONE")
    authorizer_key        = optional(string)
    authorization_scopes  = optional(list(string))
    api_key_required      = optional(bool)
    operation_name        = optional(string)
    request_models        = optional(map(string))
    request_parameters    = optional(map(bool))
    request_validator_key = optional(string)
  }))
  description = "Methods keyed by a name of your choice. resource_key names an entry of resources, child_resources or grandchild_resources; null means the root. authorization is NONE, AWS_IAM, CUSTOM or COGNITO_USER_POOLS. authorizer_key, request_validator_key name entries of authorizers and request_validators. request_models maps a content type to a model name"
}

variable "method_responses" {
  type = map(object({
    method_key          = string
    status_code         = string
    response_models     = optional(map(string))
    response_parameters = optional(map(bool))
  }))
  description = "Method responses keyed by a name of your choice. method_key names an entry of methods"
}


## Integrations
variable "integrations" {
  type = map(object({
    type                    = string
    uri                     = optional(string)
    integration_http_method = optional(string)
    integration_target      = optional(string)
    connection_type         = optional(string)
    connection_id           = optional(string)
    vpc_link_key            = optional(string)
    credentials             = optional(string)
    cache_key_parameters    = optional(list(string))
    cache_namespace         = optional(string)
    content_handling        = optional(string)
    passthrough_behavior    = optional(string)
    request_parameters      = optional(map(string))
    request_templates       = optional(map(string))
    timeout_milliseconds    = optional(number)
    tls_config = optional(object({
      insecure_skip_verification = optional(bool)
    }))
  }))
  description = "One integration per method. The key must be an entry of methods. type is AWS, AWS_PROXY, HTTP, HTTP_PROXY or MOCK. vpc_link_key names an entry of vpc_links and sets connection_type to VPC_LINK"
}

variable "integration_responses" {
  type = map(object({
    method_key          = string
    status_code         = string
    selection_pattern   = optional(string)
    content_handling    = optional(string)
    response_parameters = optional(map(string))
    response_templates  = optional(map(string))
  }))
  description = "Integration responses keyed by a name of your choice. method_key names an entry of methods; a method response with the same status code should exist"
}

variable "vpc_links" {
  type = map(object({
    target_arns = list(string)
    description = optional(string)
  }))
  description = "VPC links to Network Load Balancers, keyed by a name of your choice"
}


## Authorizers, Models, Validators, Gateway Responses
variable "authorizers" {
  type = map(object({
    type                             = optional(string, "TOKEN")
    authorizer_uri                   = optional(string)
    authorizer_credentials           = optional(string)
    authorizer_result_ttl_in_seconds = optional(number)
    identity_source                  = optional(string)
    identity_validation_expression   = optional(string)
    provider_arns                    = optional(list(string))
  }))
  description = "Authorizers keyed by name. type is TOKEN, REQUEST or COGNITO_USER_POOLS. TOKEN and REQUEST use authorizer_uri (the Lambda invoke ARN); COGNITO_USER_POOLS uses provider_arns"
}

variable "models" {
  type = map(object({
    content_type = string
    schema       = string
    description  = optional(string)
  }))
  description = "JSON-schema models keyed by model name"
}

variable "request_validators" {
  type = map(object({
    validate_request_body       = optional(bool)
    validate_request_parameters = optional(bool)
  }))
  description = "Request validators keyed by name"
}

variable "gateway_responses" {
  type = map(object({
    status_code         = optional(string)
    response_parameters = optional(map(string))
    response_templates  = optional(map(string))
  }))
  description = "Gateway responses keyed by response type, for example DEFAULT_4XX, DEFAULT_5XX or UNAUTHORIZED"
}


## Documentation
variable "documentation_parts" {
  type = map(object({
    properties = string
    location = object({
      type        = string
      method      = optional(string)
      name        = optional(string)
      path        = optional(string)
      status_code = optional(string)
    })
  }))
  description = "Documentation parts keyed by a name of your choice. properties is a JSON string"
}

variable "documentation_versions" {
  type = map(object({
    description = optional(string)
  }))
  description = "Documentation versions keyed by version name. A stage can use one through documentation_version_key"
}


## Deployment and Stages
variable "deployment_description" {
  type        = string
  description = "Description of the deployment"
}

variable "deployment_variables" {
  type        = map(string)
  description = "Variables for the deployment"
}

variable "client_certificates" {
  type = map(object({
    description = optional(string)
  }))
  description = "Client certificates API Gateway uses to call backends, keyed by a name of your choice"
}

variable "stages" {
  type = map(object({
    description               = optional(string)
    cache_cluster_enabled     = optional(bool)
    cache_cluster_size        = optional(string)
    client_certificate_key    = optional(string)
    documentation_version_key = optional(string)
    variables                 = optional(map(string))
    xray_tracing_enabled      = optional(bool)
    access_log_format         = optional(string)
    canary_settings = optional(object({
      deployment_id            = optional(string)
      percent_traffic          = optional(number)
      stage_variable_overrides = optional(map(string))
      use_stage_cache          = optional(bool)
    }))
  }))
  description = "Stages keyed by stage name. access_log_format creates a CloudWatch log group and turns on access logging. client_certificate_key and documentation_version_key name entries of client_certificates and documentation_versions"
}

variable "access_log_retention_in_days" {
  type        = number
  description = "Days to retain stage access logs. Valid values: 0 (never expire), 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653"
}

variable "method_settings" {
  type = map(object({
    stage_key   = string
    method_path = string
    settings = object({
      cache_data_encrypted                       = optional(bool)
      cache_ttl_in_seconds                       = optional(number)
      caching_enabled                            = optional(bool)
      data_trace_enabled                         = optional(bool)
      logging_level                              = optional(string)
      metrics_enabled                            = optional(bool)
      require_authorization_for_cache_control    = optional(bool)
      throttling_burst_limit                     = optional(number)
      throttling_rate_limit                      = optional(number)
      unauthorized_cache_control_header_strategy = optional(string)
    })
  }))
  description = "Method settings keyed by a name of your choice. stage_key names an entry of stages. method_path is '*/*' for all methods or '<resource path>/<http method>'"
}

variable "account" {
  type = object({
    cloudwatch_role_arn = string
  })
  description = "Account-level setting for the CloudWatch role API Gateway uses to write logs. It exists once per account and region, so use null unless this module owns it"
}


## Usage Plans
variable "api_keys" {
  type = map(object({
    description = optional(string)
    enabled     = optional(bool)
    customer_id = optional(string)
    value       = optional(string)
  }))
  description = "API keys keyed by name. Leave value null to let AWS generate it (recommended); a value set here is stored in state and plans"
}

variable "usage_plans" {
  type = map(object({
    description  = optional(string)
    product_code = optional(string)
    api_stages = optional(list(object({
      stage_key = string
      throttle = optional(list(object({
        path        = string
        burst_limit = optional(number)
        rate_limit  = optional(number)
      })), [])
    })), [])
    quota_settings = optional(object({
      limit  = number
      offset = optional(number)
      period = string
    }))
    throttle_settings = optional(object({
      burst_limit = optional(number)
      rate_limit  = optional(number)
    }))
  }))
  description = "Usage plans keyed by name. api_stages[].stage_key names an entry of stages"
}

variable "usage_plan_keys" {
  type = map(object({
    usage_plan_key = string
    api_key_key    = string
    key_type       = optional(string, "API_KEY")
  }))
  description = "Links of API keys to usage plans, keyed by a name of your choice. usage_plan_key and api_key_key name entries of usage_plans and api_keys"
}


## Custom Domain
variable "domain" {
  type = object({
    domain_name                            = string
    regional_certificate_arn               = optional(string)
    certificate_arn                        = optional(string)
    endpoint_types                         = optional(list(string), ["REGIONAL"])
    security_policy                        = optional(string, "TLS_1_2")
    ip_address_type                        = optional(string)
    ownership_verification_certificate_arn = optional(string)
    policy                                 = optional(string)
    mutual_tls = optional(object({
      truststore_uri     = string
      truststore_version = optional(string)
    }))
  })
  description = "Custom domain name. Use regional_certificate_arn for REGIONAL and PRIVATE domains and certificate_arn (an ACM certificate in us-east-1) for EDGE. Use null for no custom domain"
}

variable "base_path_mappings" {
  type = map(object({
    stage_key = string
    base_path = optional(string)
  }))
  description = "Base path mappings from the custom domain to a stage, keyed by a name of your choice. stage_key names an entry of stages. A null base_path maps the root. Needs domain"
}

variable "domain_name_access_associations" {
  type = map(object({
    access_association_source      = string
    access_association_source_type = optional(string, "VPCE")
    domain_name_arn                = optional(string)
  }))
  description = "Access associations that let a VPC endpoint reach a private custom domain. A null domain_name_arn uses this module's domain. Needs domain"
}
