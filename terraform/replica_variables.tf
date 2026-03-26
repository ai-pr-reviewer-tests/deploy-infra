variable "replica_instance_class" {
  description = "Instance class for the read replica"
  type        = string
  default     = "db.r6g.large"
}

variable "private_hosted_zone_id" {
  description = "Route53 private hosted zone ID for internal DNS"
  type        = string
}

variable "replica_enabled" {
  description = "Whether to create the read replica"
  type        = bool
  default     = true
}
