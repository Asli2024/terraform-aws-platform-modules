# CloudWatch dashboard example

Creates a dashboard for an existing ECS service, ALB, blue/green target groups,
and optionally an RDS instance. It also creates an SNS topic and optional email
subscriptions. The dashboard references existing resources; this example does
not create the ECS, ALB, RDS resources, or CloudWatch alarms.

## Prerequisites

- Existing ECS cluster and service names in the specified Region. ECS task
  count widgets require Container Insights metrics.
- An ALB ARN suffix in `app/<name>/<id>` form and full blue and green target
  group ARNs. For example, derive the suffix from the ALB module's `arn` output
  with `split(":", module.alb.arn)[5]`, and pass its `blue_target_group_arn`
  and `green_target_group_arn` outputs in the map.
- Optionally, an existing RDS instance identifier. Set
  `rds_instance_identifier = null` to omit the database section.
- Permission to create CloudWatch dashboards, SNS topics, policies, and
  subscriptions. Choose an environment name whose generated
  `<environment>-cloudwatch-alarms` topic name is available.

Replace the placeholders in `example.tfvars` with identifiers from your
account. Add real email addresses to `alarm_email` if notifications are
desired; each recipient must confirm the subscription before receiving email.

```sh
terraform init
terraform plan -var-file=example.tfvars
terraform apply -var-file=example.tfvars
```

The `sns_topic_arn` output can be supplied as an item in the `alarm_actions`
list of the ECS, ALB, or RDS modules. The dashboard alone does not attach
alarms or trigger notifications. If those modules already exist, update their
alarm actions separately. Graphs may be empty until metrics are emitted.
