# Code used for preflight testing configuration

# Look up the existing IAM OIDC identity provider that trusts GitHub
data "aws_iam_openid_connect_provider" "github_actions" {
  url = "https://token.actions.githubusercontent.com"
}

# Used to build the ARN of the permissions boundary policy
data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    principals {
      identifiers = [data.aws_iam_openid_connect_provider.github_actions.arn]
      type        = "Federated"
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"

      # The repos and branches defined in var.preflight_allowed_repos_branches
      # will be able to assume this IAM role
      values = [
        for a in var.preflight_allowed_repos_branches :
        "repo:${a["org"]}/${a["repo"]}:ref:refs/heads/${a["branch"]}"
      ]
    }
  }
}

# Code being tested in this repository (the repository root)
module "under_test" {
  source = "../"

  name_prefix        = var.preflight_username
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json

  # The workflow's IAM role can only create roles that have this boundary
  permissions_boundary = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/${var.preflight_permissions_boundary_name}"
}
