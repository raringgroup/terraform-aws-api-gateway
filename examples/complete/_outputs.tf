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
##  examples/complete/_outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "id" {
  description = "The REST API identifier."
  value       = module.api_gateway.id
}

output "stage_invoke_urls" {
  description = "URLs that invoke each stage."
  value       = module.api_gateway.stage_invoke_urls
}

output "resource_paths" {
  description = "Full paths of the resources."
  value       = module.api_gateway.resource_paths
}
