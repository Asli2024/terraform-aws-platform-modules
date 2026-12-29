locals {
  alb_alarms = {
    for name, cfg in {
      elb-5xx = {
        metric      = "HTTPCode_ELB_5XX_Count"
        threshold   = var.elb_5xx_alarm_threshold
        description = "The load balancer is returning 5XX errors, for example because no healthy targets exist"
      }
      target-connection-errors = {
        metric      = "TargetConnectionErrorCount"
        threshold   = var.target_connection_error_alarm_threshold
        description = "The load balancer cannot connect to targets. Check the port and security groups"
      }
      rejected-connections = {
        metric      = "RejectedConnectionCount"
        threshold   = 0
        description = "The load balancer reached its connection limit and is rejecting clients"
      }
    } : name => cfg if var.enable_alarms
  }
}
