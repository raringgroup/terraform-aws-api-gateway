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
##  domain.tf
##
##  Custom domain name, base path mappings and domain name access associations.
## ----------------------------------------------------------------------------

locals {
  domain_enabled = module.context.enabled && var.domain != null
  domain_private = var.domain != null && contains(var.domain.endpoint_types, "PRIVATE")
}

resource "aws_api_gateway_domain_name" "this" {
  count = local.domain_enabled ? 1 : 0

  domain_name                            = var.domain.domain_name
  certificate_arn                        = var.domain.certificate_arn
  regional_certificate_arn               = var.domain.regional_certificate_arn
  security_policy                        = var.domain.security_policy
  ownership_verification_certificate_arn = var.domain.ownership_verification_certificate_arn
  policy                                 = var.domain.policy
  tags                                   = module.context.tags

  endpoint_configuration {
    types           = var.domain.endpoint_types
    ip_address_type = var.domain.ip_address_type
  }

  dynamic "mutual_tls_authentication" {
    for_each = var.domain.mutual_tls == null ? [] : [var.domain.mutual_tls]
    content {
      truststore_uri     = mutual_tls_authentication.value.truststore_uri
      truststore_version = mutual_tls_authentication.value.truststore_version
    }
  }
}

resource "aws_api_gateway_base_path_mapping" "this" {
  for_each = local.domain_enabled ? var.base_path_mappings : {}

  api_id         = local.api_id
  domain_name    = one(aws_api_gateway_domain_name.this[*].domain_name)
  domain_name_id = local.domain_private ? one(aws_api_gateway_domain_name.this[*].domain_name_id) : null
  base_path      = each.value.base_path
  stage_name     = aws_api_gateway_stage.this[each.value.stage_key].stage_name
}

## Lets a VPC endpoint reach a private custom domain name.
resource "aws_api_gateway_domain_name_access_association" "this" {
  for_each = local.domain_enabled ? var.domain_name_access_associations : {}

  access_association_source      = each.value.access_association_source
  access_association_source_type = each.value.access_association_source_type
  domain_name_arn                = coalesce(each.value.domain_name_arn, one(aws_api_gateway_domain_name.this[*].arn))
  tags                           = module.context.tags
}
