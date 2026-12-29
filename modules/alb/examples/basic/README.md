# Internet-facing ALB example

Creates an internet-facing ALB with HTTP-to-HTTPS redirection and two IP
target groups for ECS CodeDeploy. The module also creates CloudWatch alarms
for ALB-generated 5XX responses, target connection errors, and rejected
connections by default.

## Prerequisites

- Two public subnets in different Availability Zones with routes to an
  internet gateway and sufficient free IP addresses.
- An existing ALB security group allowing HTTP and HTTPS inbound from the
  intended clients and outbound access to the target and health-check port.
  Target security groups must permit the ALB to reach them on port 80.
- An issued ACM certificate in the same AWS Region. Configure DNS separately.
- Optional: existing SNS topics for `alarm_actions`, with permissions allowing
  CloudWatch to publish, and an S3 bucket configured for ALB access log
  delivery. Without SNS topics, alarms are still created but send no
  notifications. Access logs are disabled unless configured.

Replace the placeholders in `example.tfvars` with resources in your account:

```sh
terraform init
terraform plan -var-file=example.tfvars
terraform apply -var-file=example.tfvars
```

The target groups contain no targets until an ECS service is connected. Use
the listener and target-group outputs with the ECS module; the ALB's alarms
are not automatically added to CodeDeploy rollback. When composing modules,
make the ECS module depend on the ALB module so the listener is created before
the ECS service. CodeDeploy owns the production listener's default action;
Terraform ignores changes to it in this mode.

Deletion protection is disabled by default in this example. If enabled,
disable it and apply before destroying. See the [module README](../..) for
logging, target group, and listener ownership details.
