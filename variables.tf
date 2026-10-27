variable "region" {
  description = "The AWS region where the EC2 instance will be created"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "The environment for the EC2 instance (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "The owner of the EC2 instance"
  type        = string
  default     = "admin"
}

variable "instances" {
  description = "A map of instance configurations"
  type = map(object({
    instance_type   = string
    volume_size     = number
    volume_type     = string
    public_key_path = string
    protect         = optional(bool, false)
    iops            = optional(number)
  }))
}
