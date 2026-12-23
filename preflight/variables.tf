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
