# AWS IAM Policies

This directory contains IAM policy definitions used by the AWS DevSecOps CI/CD pipeline.

The policies follow the principle of least privilege by granting only the AWS permissions required for the pipeline's operations.

## Directory Structure

```text
iam/
└── policies/
    ├── README.md
    └── jenkins-agent-ecr-policy.json
```

## Available Policies

### Jenkins Agent ECR Policy

**File:** `jenkins-agent-ecr-policy.json`

This policy provides the Jenkins Agent with permissions to authenticate with Amazon Elastic Container Registry (ECR) and push or pull Docker images from the project repository.

**AWS Region:** `ap-south-1`

**ECR Repository:** `aws-devsecops-cicd-pipeline`

**Repository ARN:**

```text
arn:aws:ecr:ap-south-1:769455123537:repository/aws-devsecops-cicd-pipeline
```

### Permissions Included

| Permission | Purpose |
|---|---|
| `ecr:GetAuthorizationToken` | Authenticate with Amazon ECR |
| `ecr:BatchCheckLayerAvailability` | Check image layer availability |
| `ecr:InitiateLayerUpload` | Start image layer upload |
| `ecr:UploadLayerPart` | Upload image layer parts |
| `ecr:CompleteLayerUpload` | Complete image layer upload |
| `ecr:PutImage` | Publish Docker images |
| `ecr:BatchGetImage` | Retrieve image manifests |
| `ecr:GetDownloadUrlForLayer` | Download image layers |

## IAM Integration

The Jenkins Agent uses the IAM role:

```text
jenkins-agent-ssm-role
```

The ECR policy is attached to or associated with the appropriate IAM role to authorize the pipeline's ECR operations.

AWS IAM role-based authentication avoids storing long-term AWS access keys in Jenkins configuration or application scripts.

## Security Practices

- Follow the principle of least privilege.
- Restrict ECR repository actions to the required project repository.
- Keep IAM policy files under version control.
- Never commit AWS access keys, secret keys, passwords, or tokens.
- Review permissions before reusing policies in another AWS account.
- Use IAM roles instead of long-term access keys wherever possible.

## Important Notes

The `ecr:GetAuthorizationToken` action requires `"Resource": "*"`.

The remaining ECR actions are scoped to the project repository ARN in the supplied policy.

Review the account ID, region, repository ARN, and role association before applying this policy in another environment.

---

**Project:** AWS DevSecOps CI/CD Pipeline

**Cloud Provider:** Amazon Web Services

**Service:** AWS Identity and Access Management (IAM) and Amazon ECR
