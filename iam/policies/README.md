# IAM Policies

This directory contains the custom AWS IAM permissions used by the Jenkins Agent in the DevSecOps CI/CD pipeline.

## Files

| File | Purpose |
|---|---|
| `jenkins-agent-ecr-policy.json` | Defines the permissions required for Amazon ECR authentication and Docker image push/pull operations. |

## Security Design

- Follows the principle of least privilege.
- Restricts ECR repository operations to the project repository wherever supported.
- Uses the required `ecr:GetAuthorizationToken` permission for registry authentication.
- Avoids granting broad administrative permissions.

## Usage

Attach the policy to the Jenkins Agent IAM role:

`jenkins-agent-ssm-role`

Review the policy before attaching it to any AWS IAM role. Adapt account IDs, region, and repository ARN when deploying in another AWS environment.

## Important

This policy is intended for the Jenkins Agent's ECR operations. It does not replace the separate permissions needed for Systems Manager administration.
