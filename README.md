# terraform-aws-api-gateway

Terraform module to deploy an [Amazon API Gateway REST API](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-rest-api.html) (API Gateway v1) with its resources, methods, integrations, authorizers, models, deployment, stages, usage plans and custom domain.

For HTTP and WebSocket APIs use [`terraform-aws-http-api-gateway`](https://github.com/raringgroup/terraform-aws-http-api-gateway).

Part of the [Raring Group](https://github.com/raringgroup) Terraform module library.

## Resources

| Resource | File | Driven by |
|----------|------|-----------|
| `aws_api_gateway_rest_api` | `rest-api.tf` | `rest_api` |
| `aws_api_gateway_rest_api_policy` | `rest-api.tf` | `rest_api_policy` |
| `aws_api_gateway_rest_api_put` | `rest-api.tf` | `rest_api_put` |
| `aws_api_gateway_resource` | `resources.tf` | `resources`, `child_resources`, `grandchild_resources` |
| `aws_api_gateway_method` | `resources.tf` | `methods` |
| `aws_api_gateway_method_response` | `resources.tf` | `method_responses` |
| `aws_api_gateway_integration` | `integrations.tf` | `integrations` |
| `aws_api_gateway_integration_response` | `integrations.tf` | `integration_responses` |
| `aws_api_gateway_vpc_link` | `integrations.tf` | `vpc_links` |
| `aws_api_gateway_authorizer` | `integrations.tf` | `authorizers` |
| `aws_api_gateway_model` | `integrations.tf` | `models` |
| `aws_api_gateway_request_validator` | `integrations.tf` | `request_validators` |
| `aws_api_gateway_gateway_response` | `integrations.tf` | `gateway_responses` |
| `aws_api_gateway_documentation_part` | `deployment.tf` | `documentation_parts` |
| `aws_api_gateway_documentation_version` | `deployment.tf` | `documentation_versions` |
| `aws_api_gateway_client_certificate` | `deployment.tf` | `client_certificates` |
| `aws_api_gateway_deployment` | `deployment.tf` | always created; redeploys on any change |
| `aws_api_gateway_stage` | `deployment.tf` | `stages` |
| `aws_api_gateway_method_settings` | `deployment.tf` | `method_settings` |
| `aws_api_gateway_account` | `deployment.tf` | `account` |
| `aws_api_gateway_api_key` | `usage-plans.tf` | `api_keys` |
| `aws_api_gateway_usage_plan` | `usage-plans.tf` | `usage_plans` |
| `aws_api_gateway_usage_plan_key` | `usage-plans.tf` | `usage_plan_keys` |
| `aws_api_gateway_domain_name` | `domain.tf` | `domain` |
| `aws_api_gateway_base_path_mapping` | `domain.tf` | `base_path_mappings` |
| `aws_api_gateway_domain_name_access_association` | `domain.tf` | `domain_name_access_associations` |

Stage access logs also create an `aws_cloudwatch_log_group` per stage that sets `access_log_format`.

## Usage

```hcl
module "api_gateway" {
  source = "git::https://github.com/raringgroup/terraform-aws-api-gateway.git?ref=v0.1.0"

  context = module.context.self

  rest_api        = { endpoint_types = ["REGIONAL"] }
  rest_api_policy = null
  rest_api_put    = null

  resources            = { pets = { path_part = "pets" } }
  child_resources      = {}
  grandchild_resources = {}

  methods = {
    list_pets = { http_method = "GET", resource_key = "pets" }
  }
  integrations = {
    list_pets = { type = "HTTP_PROXY", uri = "https://example.com/pets", integration_http_method = "GET" }
  }

  # The module has no variable defaults. Pass the remaining inputs, see examples/complete.
}
```

The module has no variable defaults, so every input is passed. `examples/complete` shows each one.

Naming and tagging come from [`terraform-null-context`](https://github.com/raringgroup/terraform-null-context). Add `_context.tf` to the calling configuration and pass `context = module.context.self`.

### How the inputs fit together

- Each map is keyed by a name you choose. Other inputs refer to those names: a method points at a resource with `resource_key`, an integration shares the key of its method, a stage is referenced by `stage_key`, and so on.
- A `resource_key` of `null` puts a method on the API root.
- Resources nest up to three levels: `resources` under the root, `child_resources` under those, `grandchild_resources` under those. Keys must be unique across the three.
- The deployment redeploys automatically when any resource, method, integration, authorizer, model, validator or gateway response changes.
- `rest_api_put` imports an OpenAPI definition. Do not combine it with `rest_api.body`.
- Custom domains: REGIONAL and PRIVATE use `regional_certificate_arn`; EDGE uses `certificate_arn` (an ACM certificate in `us-east-1`). Private domains also use `domain_name_access_associations`.
- `account` sets the CloudWatch role for the whole account and region. Use it from one place only.

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.3.0` |
| aws | `>= 6.74.0` |

## Examples

Each example is self-contained and calls the module with `source = "../../"`.

| Example | Scenario |
|---------|----------|
| [`complete`](examples/complete) | REST API with a mock and an HTTP proxy integration, a request validator, a model, a stage with access logs and a usage plan. |

## Inputs and outputs

See `_variables.tf` and `_outputs.tf` for all inputs and outputs.

## Versioning

Releases follow semantic versioning and are tagged `vX.Y.Z`. Pin `?ref=` to a tag.

## Contributing

Work happens on `develop` through feature branches and pull requests. See the Raring Group gitflow standards.

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

`_context.tf` is derived from [cloudposse/terraform-null-label](https://github.com/cloudposse/terraform-null-label), Copyright 2017-2020 Cloud Posse, LLC, under Apache-2.0.
