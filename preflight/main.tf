# Code used for preflight testing configuration

# Look up the existing IAM OIDC identity provider that trusts GitHub
data "aws_iam_openid_connect_provider" "github_actions" {
  url = "https://token.actions.githubusercontent.com"
}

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
}
