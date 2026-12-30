# Code being tested in this repository

provider "aws" {
  region = "us-east-2"
}

# Default trust policy: allow EC2 instances to assume this role
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# Create a role for EC2
resource "aws_iam_role" "instance" {
  name_prefix = var.name_prefix
  # Use the trust policy passed in (e.g. by preflight), otherwise the EC2 default
  assume_role_policy = coalesce(
    var.assume_role_policy,
    data.aws_iam_policy_document.ec2_assume_role.json,
  )
  # Caps what the role can do, regardless of the policies attached to it
  permissions_boundary = var.permissions_boundary
}

# AWS Admin policy
data "aws_iam_policy_document" "ec2_admin_permissions" {
  statement {
    effect    = "Allow"
    actions   = ["ec2:*"]
    resources = ["*"]
  }
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy" "example" {
  role   = aws_iam_role.instance.id
  policy = data.aws_iam_policy_document.ec2_admin_permissions.json
}

resource "aws_iam_instance_profile" "instance" {
  role = aws_iam_role.instance.name
}
