# ECS CodeDeploy example

This example creates an ECS Fargate service, a CodeDeploy blue/green deployment
group, and service alarms using existing network, ALB, and IAM resources.
It expects an ARM64-compatible image listening on port 80. The module creates
target-group 5XX rollback alarms by default; `deployment_alarm_names` adds
optional existing rollback alarms.

## Prerequisites

- Two private subnets in different Availability Zones, with connectivity to
  the image registry, CloudWatch Logs, and any configured secret services.
- An ALB with a production listener and two distinct IP target groups. The
  listener must initially forward to the primary target group. Configure
  target health checks for the application and security groups allowing the
  ALB to reach the tasks on port 80.
- An ECS execution role with image pull and log permissions, an application
  task role, and a CodeDeploy service role. If `secrets` is supplied, the
  execution role also needs permission to read those secrets and any required
  KMS permissions.
- An ARM64 image URI with a unique tag or digest. Set `image` to an image that
  already exists; the placeholder in `example.tfvars` is not deployable.

Optionally set `alarm_actions` to existing SNS topics. Their policies must
allow EventBridge to publish deployment notifications. Tune the module's
alarm thresholds for your traffic, especially during the 10% canary. The
example does not create these prerequisites.

## Usage

Replace the placeholders in `example.tfvars` with resources in your account,
then run:

```sh
terraform init
terraform plan -var-file=example.tfvars
terraform apply -var-file=example.tfvars
```

The apply creates the initial service but does not deploy later revisions.
Your pipeline must start a CodeDeploy deployment using the exported application
and deployment group names and an AppSpec specifying the exported
`task_definition_arn`, container name `web`, and port `80`. Include network
configuration when changing it. The latest registered revision is not
necessarily the one currently running.

Plain environment values can appear in Terraform state and plan files; do not
put secrets in `environment_variables`. Use `secrets` for secret ARNs. See the
[module README](../..) for listener ownership, rollback, and migration details.
