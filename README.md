# oidc-aws-terraform-test
A test repository to demonstrate OIDC authentication between Github and AWS to run Terraform-related Github Actions.

## Provisioning Github as a Provider

Before Using this repository, the GitHub identity provider needs to be provisioned using the following command:
```
aws iam create-open-id-connect-provider --url https://token.actions.githubusercontent.com --client-id-list sts.amazonaws.com
```

## Creating the Permissions Boundary
The preflight code creates an IAM role. To limit what that role can do, create a customer managed IAM policy named `oidc-aws-terraform-test-boundary` with the following JSON:

```
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "MaximumPreflightPermissions",
            "Effect": "Allow",
            "Action": "ec2:*",
            "Resource": "*"
        }
    ]
}
```

This policy must exist before the workflow runs. It is used as a permissions boundary, so it does not need to be attached to anything.

## Creating the IAM Role
Additionally, an IAM role for the preflight code in this repository must be created.

In the following code, AWS_USER_ID is the user id for your AWS account and SUBJECT_CLAIM_PREFIX is the default subject claim prefix that can be found by visiting `https://github.com/<YOUR GITHUB USERNAME>/<YOUR GITHUB REPO NAME>/settings/actions/oidc-configuration`.

The role must be created with the following Trust Relationship Declaration:

```
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::<AWS_USER_ID>:oidc-provider/token.actions.githubusercontent.com"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringEquals": {
                    "token.actions.githubusercontent.com:sub": "<SUBJECT_CLAIM_PREFIX>:ref:refs/heads/main",
                    "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
                }
            }
        }
    ]
}
```

The role must then have the following permissions added to it as an inline policy:

```
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "FindOidcProvider",
            "Effect": "Allow",
            "Action": "iam:ListOpenIDConnectProviders",
            "Resource": "*"
        },
        {
            "Sid": "ReadGithubOidcProvider",
            "Effect": "Allow",
            "Action": "iam:GetOpenIDConnectProvider",
            "Resource": "arn:aws:iam::<AWS_USER_ID>:oidc-provider/token.actions.githubusercontent.com"
        },
        {
            "Sid": "WritePreflightRoleWithBoundary",
            "Effect": "Allow",
            "Action": [
                "iam:CreateRole",
                "iam:PutRolePolicy"
            ],
            "Resource": "arn:aws:iam::<AWS_USER_ID>:role/oidc_aws_terraform_test_preflight_job*",
            "Condition": {
                "StringEquals": {
                    "iam:PermissionsBoundary": "arn:aws:iam::<AWS_USER_ID>:policy/oidc-aws-terraform-test-boundary"
                }
            }
        },
        {
            "Sid": "ManagePreflightRole",
            "Effect": "Allow",
            "Action": [
                "iam:GetRole",
                "iam:DeleteRole",
                "iam:GetRolePolicy",
                "iam:DeleteRolePolicy",
                "iam:ListRolePolicies",
                "iam:ListAttachedRolePolicies",
                "iam:ListInstanceProfilesForRole",
                "iam:PassRole"
            ],
            "Resource": "arn:aws:iam::<AWS_USER_ID>:role/oidc_aws_terraform_test_preflight_job*"
        },
        {
            "Sid": "ManagePreflightInstanceProfile",
            "Effect": "Allow",
            "Action": [
                "iam:CreateInstanceProfile",
                "iam:GetInstanceProfile",
                "iam:DeleteInstanceProfile",
                "iam:AddRoleToInstanceProfile",
                "iam:RemoveRoleFromInstanceProfile"
            ],
            "Resource": "arn:aws:iam::<AWS_USER_ID>:instance-profile/terraform-*"
        }
    ]
}
```
Once this is done, name and save the policy. Finally, set `role-to-assume` in `.github/workflows/main.yml` to the ARN of the role.

(Note: the condition on `iam:CreateRole` and `iam:PutRolePolicy` only allows the workflow to create or change roles that have the permissions boundary. This role should never be granted `iam:DeleteRolePermissionsBoundary`, `iam:PutRolePermissionsBoundary`, since these would let the workflow bypass or edit the boundary policy.)

