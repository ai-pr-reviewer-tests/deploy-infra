variable "ecr_repository_url" {
  description = "ECR repository URL for the container image"
  type        = string
  default     = "222222222.dkr.ecr.us-east-1.amazonaws.com/payments-api"
}

variable "image_tag" {
  description = "Container image tag to deploy"
  type        = string
  default     = "latest"
}
