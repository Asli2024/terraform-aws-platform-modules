# Internet-facing application load balancer module

This module provisions an internet-facing IPv4 Application Load Balancer (ALB)
with HTTP and HTTPS listeners, optional blue/green target groups, and CloudWatch
alarms. Use it to expose an application over HTTPS, including an ECS
CodeDeploy deployment. Supply public subnets, ALB security groups, an ACM
certificate, and either an existing target group or a VPC for new target groups.

## Usage

The following module call can replace the call in
[`examples/basic/main.tf`](examples/basic/main.tf); its `../..` source is
relative to the `examples/basic` caller directory. Use that directory's
provider configuration and replace the example IDs and ARNs with existing
resources in your account. Omit `waf_arn` if no WAF association is needed.

```hcl
module "alb" {
  source = "../.."

  name                            = "example-alb"
  public_subnet_ids               = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids              = ["sg-0123456789abcdef0"]
  certificate_arn                 = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-4234-9234-123456789012"
  waf_arn                         = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/example/12345678-1234-4234-9234-123456789012"
  create_blue_green_target_groups = true
  vpc_id                          = "vpc-0123456789abcdef0"
}
```

The new target groups have no targets until a service registers them. The
[basic example](examples/basic) exposes caller variables and module outputs.

## Prerequisites

- Configure the AWS provider in the desired Region and supply an issued ACM
  certificate in that Region.
- Supply at least two public subnets in different Availability Zones, with
  routes to an internet gateway and sufficient free IP addresses.
- Supply existing ALB security groups allowing inbound TCP 80 and 443 from
  intended clients and outbound access to the target and health-check ports.
  Target security groups must allow the corresponding inbound traffic.
- Supply a VPC ID in blue/green mode, or an existing target group ARN in the
  default mode. If associating a WAF, supply a regional WAFv2 Web ACL ARN in
  the same AWS account and Region. The module does not create the VPC, subnets,
  security groups, certificate, Web ACL, DNS records, or target registrations.

## Behaviour and operational considerations

### Listeners and target groups

HTTP requests on port 80 receive a 301 redirect to HTTPS on port 443. The
HTTPS listener uses the configured ACM certificate and `ssl_policy` (default
`ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09`); check client compatibility
before changing it. The ALB enables HTTP/2, drops invalid headers, uses
defensive desync mitigation, and is configured not to fail open if WAF is
unavailable. Optionally set `waf_arn` to the ARN of an existing regional
WAFv2 Web ACL. The ALB module creates only the association; it does not create
or modify the Web ACL or its rules. A CloudFront-scoped Web ACL cannot be
associated with an ALB.

With the default `create_blue_green_target_groups = false`, provide
`existing_target_group_arn`. Terraform manages the HTTPS listener's forward
action; this mode is not suitable for CodeDeploy-managed traffic shifting.

Set `create_blue_green_target_groups = true` and provide `vpc_id` to create
two IP target groups for ECS and CodeDeploy. Omit `existing_target_group_arn`
in this mode. Configure the target port, protocol and health checks for the
application; defaults are HTTP port 80 and path `/`, matching status `200`.
To connect these outputs to the ECS module, use:

```hcl
production_listener_arn      = module.alb.production_listener_arn
target_group_arn             = module.alb.target_group_arn
replacement_target_group_arn = module.alb.replacement_target_group_arn
depends_on                   = [module.alb]
```

The explicit module dependency ensures the listener has attached the initial
target group before ECS creates its service.

In this mode CodeDeploy owns the HTTPS listener's default action after initial
creation: Terraform ignores **all** changes to that action, including manual
drift, to avoid undoing a traffic shift. Monitor and manage it through the
deployment workflow. Target groups alternate roles between deployments.

Switching between modes replaces the HTTPS listener and can interrupt traffic.
Configure the ECS service, CodeDeploy role, deployment group and deployment
pipeline separately. These ALB alarms are not automatically attached to
CodeDeploy rollback.

### Access logs

Access logging is optional and disabled by default. To enable it, supply
`access_logs = { bucket = "your-bucket", prefix = "your-prefix" }`. The existing
bucket must be in the same region and have a policy permitting ELB log
delivery; it must meet [AWS access logging bucket
requirements](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/enable-access-logging.html),
including supported encryption. The module does not create or alter the bucket.
Access logs can contain request information, so apply appropriate retention and
access controls.

### Monitoring and deletion protection

The module creates CloudWatch alarms by default for ALB-generated 5XX
responses, target connection errors, and rejected connections. They evaluate
one-minute periods for three consecutive periods; thresholds for the first two
are configurable. Supply existing SNS topic ARNs through `alarm_actions` for
notifications, or set `enable_alarms = false` to disable these alarms. An
empty `alarm_actions` list creates alarms without notifications. These alarms
are not automatically attached to a CodeDeploy deployment group.

Deletion protection is disabled by default. If enabled, disable it and apply
that change before destroying the ALB.

## Generated Terraform reference

<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_metric_alarm.alb](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_lb.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb) | resource |
| [aws_lb_listener.http](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener.https_codedeploy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener.https_external](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_target_group.blue](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |
| [aws_lb_target_group.green](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |
| [aws_wafv2_web_acl_association.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl_association) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_access_logs"></a> [access\_logs](#input\_access\_logs) | Optional existing S3 bucket and prefix for ALB access logs; the bucket must have a delivery policy. | <pre>object({<br/>    bucket = string<br/>    prefix = optional(string, "")<br/>  })</pre> | `null` | no |
| <a name="input_alarm_actions"></a> [alarm\_actions](#input\_alarm\_actions) | SNS topic ARNs to notify. | `list(string)` | `[]` | no |
| <a name="input_certificate_arn"></a> [certificate\_arn](#input\_certificate\_arn) | ARN of an ACM certificate in the ALB's region for the HTTPS listener. | `string` | n/a | yes |
| <a name="input_create_blue_green_target_groups"></a> [create\_blue\_green\_target\_groups](#input\_create\_blue\_green\_target\_groups) | Create two IP target groups for ECS CodeDeploy and allow CodeDeploy to manage HTTPS listener forwarding. | `bool` | `false` | no |
| <a name="input_elb_5xx_alarm_threshold"></a> [elb\_5xx\_alarm\_threshold](#input\_elb\_5xx\_alarm\_threshold) | 5XX errors per minute generated by the load balancer itself. | `number` | `5` | no |
| <a name="input_enable_alarms"></a> [enable\_alarms](#input\_enable\_alarms) | Create the load balancer alarms. | `bool` | `true` | no |
| <a name="input_enable_deletion_protection"></a> [enable\_deletion\_protection](#input\_enable\_deletion\_protection) | Enable deletion protection for the ALB. | `bool` | `false` | no |
| <a name="input_existing_target_group_arn"></a> [existing\_target\_group\_arn](#input\_existing\_target\_group\_arn) | Existing target group ARN used when blue/green target groups are not created. | `string` | `null` | no |
| <a name="input_health_check_matcher"></a> [health\_check\_matcher](#input\_health\_check\_matcher) | Successful HTTP status codes or range for target health checks. | `string` | `"200"` | no |
| <a name="input_health_check_path"></a> [health\_check\_path](#input\_health\_check\_path) | HTTP health-check path for module-created target groups. | `string` | `"/"` | no |
| <a name="input_name"></a> [name](#input\_name) | ALB name, unique within the account and region. | `string` | n/a | yes |
| <a name="input_public_subnet_ids"></a> [public\_subnet\_ids](#input\_public\_subnet\_ids) | Public subnet IDs in at least two Availability Zones, with routes to an internet gateway. | `list(string)` | n/a | yes |
| <a name="input_security_group_ids"></a> [security\_group\_ids](#input\_security\_group\_ids) | Existing ALB security groups allowing inbound HTTPS and HTTP redirects and outbound traffic to target ports. | `list(string)` | n/a | yes |
| <a name="input_ssl_policy"></a> [ssl\_policy](#input\_ssl\_policy) | ALB HTTPS security policy; verify client compatibility before changing. | `string` | `"ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to ALB resources. | `map(string)` | `{}` | no |
| <a name="input_target_connection_error_alarm_threshold"></a> [target\_connection\_error\_alarm\_threshold](#input\_target\_connection\_error\_alarm\_threshold) | Failed connections per minute from the load balancer to targets. | `number` | `5` | no |
| <a name="input_target_port"></a> [target\_port](#input\_target\_port) | Port for module-created target groups. | `number` | `80` | no |
| <a name="input_target_protocol"></a> [target\_protocol](#input\_target\_protocol) | Protocol between the ALB and module-created target groups. | `string` | `"HTTP"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID for module-created target groups. Required for blue/green mode. | `string` | `null` | no |
| <a name="input_waf_arn"></a> [waf\_arn](#input\_waf\_arn) | ARN of an optional regional WAFv2 Web ACL to associate with the ALB. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the internet-facing ALB. |
| <a name="output_blue_target_group_arn"></a> [blue\_target\_group\_arn](#output\_blue\_target\_group\_arn) | n/a |
| <a name="output_dns_name"></a> [dns\_name](#output\_dns\_name) | DNS name of the ALB. |
| <a name="output_green_target_group_arn"></a> [green\_target\_group\_arn](#output\_green\_target\_group\_arn) | n/a |
| <a name="output_production_listener_arn"></a> [production\_listener\_arn](#output\_production\_listener\_arn) | ARN of the HTTPS production listener. |
| <a name="output_replacement_target_group_arn"></a> [replacement\_target\_group\_arn](#output\_replacement\_target\_group\_arn) | Replacement target group ARN when blue/green mode is enabled. |
| <a name="output_target_group_arn"></a> [target\_group\_arn](#output\_target\_group\_arn) | Initial target group ARN. |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | Canonical hosted zone ID for Route 53 alias records. |
<!-- END_TF_DOCS -->