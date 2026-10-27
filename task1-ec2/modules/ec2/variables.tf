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

variable "instance" {
  description = "The name of the EC2 instance"
  type        = map(object({
    instance_type = string
    volume_size   = number
    volume_type   = string
    public_key_path      = string
    iops = optional(number)
    protect = optional(bool, false)
  }))
}