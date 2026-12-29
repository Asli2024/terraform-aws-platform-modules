# ECS CodeDeploy deployments

See [the basic example](examples/basic) for a module invocation using existing
networking, an ALB, and IAM roles.

This module uses an ECS CodeDeploy blue/green deployment group. The default
deployment configuration sends 10% of production traffic to the replacement
task set, then sends the remainder five minutes later. CodeDeploy automatically
rolls back deployments that fail or are stopped by an associated CloudWatch
alarm. ECS deployment circuit breakers do not apply to CodeDeploy services.

## Required caller resources

Provide the following in addition to the ECS task, networking and scaling
inputs:

- `target_group_arn` and `replacement_target_group_arn`: two distinct ALB
  target groups with `ip` target type and suitable health checks. The production
  listener must initially forward to `target_group_arn`.
- `production_listener_arn`: a listener on the same ALB. Canary traffic
  shifting requires an ALB, not an NLB.
- `codedeploy_service_role_arn`: an IAM role trusted by CodeDeploy with
  permissions for ECS, the load balancer, CloudWatch alarms, and the task
  roles it must pass. See the [AWS CodeDeploy service role
  documentation](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/codedeploy_IAM_role.html).
- The module creates target-group 5XX rollback alarms by default. Optionally
  supply existing CloudWatch alarm names in `deployment_alarm_names`; these are
  added to the rollback alarms. Tune thresholds and evaluation periods for
  your traffic and the five-minute canary. When alarms are configured,
  CodeDeploy stops if an alarm fires or if it cannot read alarm status.

ECS logs use CloudWatch Logs' default service-managed AES-256 encryption.
This is not encryption with an AWS-managed KMS key, and the module does not
associate a KMS key with the log group.

The module does not create these resources or configure listener ownership.
CodeDeploy changes listener forwarding during deployments. If Terraform manages
that listener, configure its lifecycle to avoid reverting CodeDeploy's changes
to the relevant default action. Validate that the listener initially points to
the initial target group and that your target groups and listener belong to the
same ALB.

## Deploying a new revision

Terraform creates the initial service and registers task definition revisions.
It does **not** initiate subsequent CodeDeploy deployments. Your CI/CD pipeline
must create a CodeDeploy deployment using `codedeploy_app_name` and
`codedeploy_deployment_group_name`. Supply an AppSpec containing the
`task_definition_arn` output and the container name and port. Include network
configuration in the AppSpec when changing subnets or security groups. Changing
these inputs requires a new CodeDeploy deployment; applying Terraform alone
does not roll them out. `task_definition_arn` identifies the latest revision
registered by Terraform, not necessarily the revision currently running.

CodeDeploy owns the active task definition, load balancer association and
network configuration after service creation; Application Auto Scaling owns the
desired count. Terraform ignores changes to those service fields to avoid
fighting those controllers. The original task set remains for
`blue_termination_wait_minutes` after success (five minutes by default).
Task definition revisions are retained when replaced so CodeDeploy can use
previous revisions for rollback; manage their eventual cleanup separately.

Set `environment_variables` to a map of non-secret string values. Values can
appear in Terraform state and plan files. Use `secrets` to pass Secrets Manager
or Systems Manager Parameter Store ARNs as container environment variables.
The execution role needs permission to retrieve them and any required KMS
permissions; tasks also need network connectivity to the relevant services.

## Migration

This changes the existing ECS deployment controller and introduces required
inputs; review a Terraform plan and an AWS migration procedure before applying
to a running service. Do not assume the transition is interruption-free.
`force_new_deployment`, `cloudwatch_log_kms_key_arn`, `kms_key_id`,
`kms_key_arn`, and `kms_key_alias_name` are no longer supported; remove the
input and output references from callers.
Keep any previous log-encryption KMS key enabled and accessible for as long
as historical log data encrypted with it must be read. Disassociating the key
changes encryption for newly ingested logs, not existing logs. In particular, if the
previous module-managed key is still in Terraform state, an apply might schedule
its deletion. Move its management to a separate resource before applying, and
check the plan carefully for key deletion.
