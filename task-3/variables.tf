variable "region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}

variable "account_a_profile" {
  description = "The AWS profile for account A."
  type        = string
  default     = "account_a"
}

variable "account_b_profile" {
  description = "The AWS profile for account B."
  type        = string
  default     = "account_b"
}

variable "account_a_id" {
  description = "The AWS account ID for account A."
  type        = string
  default     = "000000000000"
}

variable "account_b_id" {
  description = "The AWS account ID for account B."
  type        = string
  default     = "111111111111"
}

variable "bucket_name" {
  description = "The name of the S3 bucket to create."
  type        = string
  default     = "arrise-shared-bucket"
}

variable "group2_bucket_name" {
  description = "Bucket in account A that group2 can read"
  type        = string
  default     = "arrise-shared-bucket-group2"
}

variable "keybase_username" {
  description = "The Keybase username for encrypting the console password."
  type        = string
}