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
variable "ci_user_name" {
  description = "The name of the CI user in account A."
  type        = string
  default     = "ci"
}