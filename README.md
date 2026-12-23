# oidc-aws-terraform-test
A test repository to demonstrate OIDC authentication between Github and AWS to run Terraform-related Github Actions.

## Provisioning Github as a Provider

Before Using this repository, the GitHub identity provider needs to be provisioned using the following command:
```
aws iam create-open-id-connect-provider --url https://token.actions.githubusercontent.com --client-id-list sts.amazonaws.com
```

## Creating an IAM Policy
Additionally, an IAM policy for the preflight code in this repository must be created with the following Trust Relationship declaration:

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

Here, AWS_USER_ID is the user id for your AWS account and SUBJECT_CLAIM_PREFIX is the default subject claim prefix that can be found by visiting `https://github.com/<YOUR GITHUB USERNAME>/<YOUR GITHUB REPO NAME>/settings/actions/oidc-configuration`.

The IAM Policy must have the following permissions:
```
iam:CreateOpenIDConnectProvider
iam:GetOpenIDConnectProvider
iam:DeleteOpenIDConnectProvider
iam:UpdateOpenIDConnectProviderThumbprint
iam:TagOpenIDConnectProvider
iam:ListOpenIDConnectProviders
```
