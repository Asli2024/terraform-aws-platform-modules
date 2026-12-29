data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_lb_listener" "production" {
  arn = var.production_listener_arn
}

data "aws_lb" "production" {
  arn = data.aws_lb_listener.production.load_balancer_arn
}

data "aws_lb_target_group" "primary" {
  arn = var.target_group_arn
}

data "aws_lb_target_group" "replacement" {
  arn = var.replacement_target_group_arn
}
