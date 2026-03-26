variable "alert_email" {
  description = "Email address for alarm notifications"
  type        = string
  default     = "oncall-team@example.com"
}

variable "pagerduty_endpoint" {
  description = "PagerDuty webhook endpoint for critical alarm notifications"
  type        = string
  default     = "http://events.pagerduty.com/integration/abc123def456/enqueue"
}

variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate for HTTPS"
  type        = string
  default     = "arn:aws:acm:us-east-1:222222222:certificate/example-cert-id"
}
