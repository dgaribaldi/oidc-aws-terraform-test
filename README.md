# oidc-aws-terraform-test
A test repository to demonstrate OIDC authentication between Github and AWS to run Terraform-related Github Actions.

Before Using this repository, the GitHub identity provider needs to be provisioned using the following command:

```
aws iam create-open-id-connect-provider --url https://token.actions.githubusercontent.com --client-id-list sts.amazonaws.com
```
And an IAM policy for this repository needs to be created with the following permissions:
```
iam:CreateOpenIDConnectProvider
iam:GetOpenIDConnectProvider
iam:DeleteOpenIDConnectProvider
iam:UpdateOpenIDConnectProviderThumbprint
iam:TagOpenIDConnectProvider
iam:ListOpenIDConnectProviders
```
