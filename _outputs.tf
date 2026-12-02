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
##  _outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "id" {
  description = "The REST API identifier (empty when the module is disabled)"
  value       = try(aws_api_gateway_rest_api.this[0].id, "")
}

output "arn" {
  description = "The ARN of the REST API (empty when the module is disabled)"
  value       = try(aws_api_gateway_rest_api.this[0].arn, "")
}

output "root_resource_id" {
  description = "The identifier of the root resource of the API (empty when the module is disabled)"
  value       = try(aws_api_gateway_rest_api.this[0].root_resource_id, "")
}

output "execution_arn" {
  description = "The execution ARN prefix used in IAM policies and Lambda permissions (empty when the module is disabled)"
  value       = try(aws_api_gateway_rest_api.this[0].execution_arn, "")
}

output "created_date" {
  description = "The creation date of the API (empty when the module is disabled)"
  value       = try(aws_api_gateway_rest_api.this[0].created_date, "")
}

output "deployment_id" {
  description = "The identifier of the deployment (empty when the module is disabled)"
  value       = try(aws_api_gateway_deployment.this[0].id, "")
}

output "resource_ids" {
  description = "Resource identifiers of all levels, keyed like the resources, child_resources and grandchild_resources inputs"
  value       = local.resource_ids
}

output "resource_paths" {
  description = "Full paths of the level 1 to 3 resources, keyed like the inputs"
  value = merge(
    { for k, v in aws_api_gateway_resource.level1 : k => v.path },
    { for k, v in aws_api_gateway_resource.level2 : k => v.path },
    { for k, v in aws_api_gateway_resource.level3 : k => v.path },
  )
}

output "method_ids" {
  description = "Method identifiers, keyed like the methods input"
  value       = { for k, v in aws_api_gateway_method.this : k => v.id }
}

output "integration_ids" {
  description = "Integration identifiers, keyed like the integrations input"
  value       = { for k, v in aws_api_gateway_integration.this : k => v.id }
}

output "authorizer_ids" {
  description = "Authorizer identifiers, keyed like the authorizers input"
  value       = { for k, v in aws_api_gateway_authorizer.this : k => v.id }
}

output "model_ids" {
  description = "Model identifiers, keyed like the models input"
  value       = { for k, v in aws_api_gateway_model.this : k => v.id }
}

output "request_validator_ids" {
  description = "Request validator identifiers, keyed like the request_validators input"
  value       = { for k, v in aws_api_gateway_request_validator.this : k => v.id }
}

output "vpc_link_ids" {
  description = "VPC link identifiers, keyed like the vpc_links input"
  value       = { for k, v in aws_api_gateway_vpc_link.this : k => v.id }
}

output "stage_arns" {
  description = "Stage ARNs, keyed like the stages input"
  value       = { for k, v in aws_api_gateway_stage.this : k => v.arn }
}

output "stage_invoke_urls" {
  description = "URLs that invoke each stage, keyed like the stages input"
  value       = { for k, v in aws_api_gateway_stage.this : k => v.invoke_url }
}

output "stage_execution_arns" {
  description = "Execution ARNs of each stage, keyed like the stages input"
  value       = { for k, v in aws_api_gateway_stage.this : k => v.execution_arn }
}

output "access_log_group_arns" {
  description = "ARNs of the stage access log groups, keyed like the stages input"
  value       = { for k, v in aws_cloudwatch_log_group.access : k => v.arn }
}

output "client_certificate_ids" {
  description = "Client certificate identifiers, keyed like the client_certificates input"
  value       = { for k, v in aws_api_gateway_client_certificate.this : k => v.id }
}

output "client_certificate_pem_encoded_certificates" {
  description = "PEM-encoded client certificates, keyed like the client_certificates input"
  value       = { for k, v in aws_api_gateway_client_certificate.this : k => v.pem_encoded_certificate }
}

output "api_key_ids" {
  description = "API key identifiers, keyed like the api_keys input"
  value       = { for k, v in aws_api_gateway_api_key.this : k => v.id }
  sensitive   = true
}

output "api_key_values" {
  description = "API key values, keyed like the api_keys input"
  value       = { for k, v in aws_api_gateway_api_key.this : k => v.value }
  sensitive   = true
}

output "usage_plan_ids" {
  description = "Usage plan identifiers, keyed like the usage_plans input"
  value       = { for k, v in aws_api_gateway_usage_plan.this : k => v.id }
}

output "documentation_part_ids" {
  description = "Documentation part identifiers, keyed like the documentation_parts input"
  value       = { for k, v in aws_api_gateway_documentation_part.this : k => v.documentation_part_id }
}

output "domain_name" {
  description = "The custom domain name (empty when there is no domain)"
  value       = try(aws_api_gateway_domain_name.this[0].domain_name, "")
}

output "domain_name_arn" {
  description = "The ARN of the custom domain name (empty when there is no domain)"
  value       = try(aws_api_gateway_domain_name.this[0].arn, "")
}

output "domain_regional_domain_name" {
  description = "The regional target domain name of the custom domain, the target of a DNS alias (empty when there is no domain)"
  value       = try(aws_api_gateway_domain_name.this[0].regional_domain_name, "")
}

output "domain_regional_zone_id" {
  description = "The Route 53 hosted zone id of the regional custom domain (empty when there is no domain)"
  value       = try(aws_api_gateway_domain_name.this[0].regional_zone_id, "")
}

output "domain_cloudfront_domain_name" {
  description = "The CloudFront target domain name of an EDGE custom domain (empty when there is no domain)"
  value       = try(aws_api_gateway_domain_name.this[0].cloudfront_domain_name, "")
}

output "domain_cloudfront_zone_id" {
  description = "The Route 53 hosted zone id of an EDGE custom domain (empty when there is no domain)"
  value       = try(aws_api_gateway_domain_name.this[0].cloudfront_zone_id, "")
}

output "base_path_mapping_ids" {
  description = "Base path mapping identifiers, keyed like the base_path_mappings input"
  value       = { for k, v in aws_api_gateway_base_path_mapping.this : k => v.id }
}
