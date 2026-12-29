# Internet-facing application load balancer

Creates an IPv4 internet-facing ALB with HTTP-to-HTTPS redirect, an HTTPS
listener, TLS 1.2/1.3 policy, invalid-header dropping, defensive desync
mitigation, and optional deletion protection (disabled by default). Supply an issued ACM
certificate, existing security groups, and public subnets in at least two
Availability Zones. Subnets must route to an internet gateway and have
sufficient free IP addresses. The ALB security groups need inbound TCP 80/443
from intended clients and outbound access to the targets and health-check port;
target security groups must permit the corresponding inbound traffic.

## Target group modes

Set `create_blue_green_target_groups = true` and supply `vpc_id` to create
two IP target groups for ECS Fargate and CodeDeploy. Configure `target_port`,
`target_protocol`, and health-check inputs to match the application. Connect
the outputs to the ECS module:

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

Alternatively leave `create_blue_green_target_groups` false and provide
`existing_target_group_arn`; Terraform manages the listener action and this
mode is **not** suitable for CodeDeploy-managed traffic shifting. Switching
between modes replaces the HTTPS listener and can interrupt traffic. The module
does not create WAF, DNS records, certificates, or security groups; associate a
WAF web ACL separately when required.

## Access logs

Access logging is optional and disabled by default. To enable it, supply
`access_logs = { bucket = "your-bucket", prefix = "your-prefix" }`. The existing
bucket must be in the same region and have a policy permitting ELB log
delivery; it must meet [AWS access logging bucket
requirements](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/enable-access-logging.html),
including supported encryption. The module does not create or alter the bucket.
Access logs can contain request information, so apply appropriate retention and
access controls.

## Monitoring

The module creates CloudWatch alarms by default for ALB-generated 5XX
responses, target connection errors, and rejected connections. They evaluate
one-minute periods for three consecutive periods; thresholds for the first two
are configurable. Supply existing SNS topic ARNs through `alarm_actions` for
notifications, or set `enable_alarms = false` to disable these alarms. An
empty `alarm_actions` list creates alarms without notifications. These alarms
are not automatically attached to a CodeDeploy deployment group.

If enabled, deletion protection must be disabled and applied before destroying the ALB.
See [the basic example](examples/basic) for caller inputs. When using the ECS
module, also configure its CodeDeploy role, alarms, and deployment pipeline.
