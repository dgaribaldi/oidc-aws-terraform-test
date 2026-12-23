variable "name_prefix" {
  description = "Prefix for the name of the IAM role"
  type        = string
  default     = "local-test-user"
}

variable "assume_role_policy" {
  description = "Trust policy (JSON) for the IAM role. Defaults to allowing EC2 to assume it."
  type        = string
  default     = null
}
