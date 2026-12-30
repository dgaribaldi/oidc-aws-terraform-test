variable "preflight_allowed_repos_branches" {
  description = "Github repos/branches allowed to assume the IAM role used in preflight testing"
  type = list(object({
    org    = string
    repo   = string
    branch = string
  }))
}

variable "preflight_username" {
  description = "Create an IAM user with this user name in preflight testing"
  type        = string
}

variable "preflight_permissions_boundary_name" {
  description = "Name of the existing IAM policy used as the permissions boundary in preflight testing"
  type        = string
  default     = "oidc-aws-terraform-test-boundary"
}
