# Jenkins Agent IAM Policy – Amazon ECR Access

## 1. Overview

This document describes the IAM permissions required by the Jenkins Agent to authenticate with Amazon Elastic Container Registry (ECR) and manage Docker images for the AWS DevSecOps CI/CD Pipeline.

The Jenkins Agent uses an EC2 IAM role to access AWS services without storing long-term AWS access keys in Jenkins jobs or scripts.

## 2. IAM Role

| Property | Configuration |
|---|---|
| IAM Role | `jenkins-agent-ssm-role` |
| Attached Policy | Jenkins Agent ECR Access Policy |
| AWS Region | `ap-south-1` |
| ECR Repository | `aws-devsecops-cicd-pipeline` |
| Authentication | EC2 Instance Profile |

## 3. Required ECR Permissions

The policy contains two permission groups.

### ECR Authentication

| Action | Purpose |
|---|---|
| `ecr:GetAuthorizationToken` | Obtain an authentication token for ECR |

This action requires `"Resource": "*"` because the authorization token API does not support repository-level resource scoping.

### Repository-Level Permissions

| Action | Purpose |
|---|---|
| `ecr:BatchCheckLayerAvailability` | Check whether image layers exist |
| `ecr:CompleteLayerUpload` | Complete image layer uploads |
| `ecr:InitiateLayerUpload` | Start image layer uploads |
| `ecr:PutImage` | Publish image manifests |
| `ecr:UploadLayerPart` | Upload image layer data |
| `ecr:BatchGetImage` | Retrieve image manifests |
| `ecr:GetDownloadUrlForLayer` | Download image layers |

These permissions are restricted to the project ECR repository ARN.

## 4. Repository ARN

```text
arn:aws:ecr:ap-south-1:769455123537:repository/aws-devsecops-cicd-pipeline
```

## 5. Security Practices

- Use IAM roles instead of hardcoded AWS access keys.
- Scope ECR permissions to the required repository.
- Avoid granting administrative IAM permissions to Jenkins.
- Keep AWS credentials out of source code and GitHub.
- Review IAM permissions periodically.
- Use AWS Systems Manager for private EC2 administration.

## 6. Authentication Workflow

1. Jenkins starts the deployment stage on the Agent.
2. AWS CLI obtains temporary credentials through the EC2 instance role.
3. Jenkins requests an ECR authorization token.
4. Docker authenticates with the private ECR registry.
5. Jenkins pulls or pushes the required image.
6. Docker authentication configuration is cleaned up after the script completes.

## 7. Policy Validation

Before using the policy:

- Validate the JSON syntax.
- Confirm the AWS account ID and region.
- Confirm the repository ARN.
- Verify the role has the required permissions.
- Test ECR authentication and image operations.
- Review CloudTrail or IAM Access Analyzer findings where appropriate.

## 8. Conclusion

The Jenkins Agent uses role-based AWS authentication and repository-scoped ECR permissions to support the CI/CD pipeline while reducing reliance on long-term credentials and unnecessary permissions.
