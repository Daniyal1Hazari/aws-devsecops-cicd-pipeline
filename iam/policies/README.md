# IAM Policies

This directory contains the AWS IAM policy documents used to manage access and permissions for the DevSecOps CI/CD infrastructure.

## Policy Files

| Policy File | Purpose |
|---|---|
| `EC2-Network-ReadOnly-Policy.txt` | Read-only access to EC2 and network-related resources |
| `Jenkins-Agent-ECR-Push-policy.txt` | Allows the Jenkins Agent to authenticate with Amazon ECR and push/pull container images |
| `Jenkins-SSM-PortForwarding-Policy.txt` | Supports Systems Manager port forwarding for private infrastructure access |
| `SonarQube-EC2-Launch-policy.txt` | Permissions associated with launching the SonarQube EC2 instance |
| `SonarQube-Provisioning-Policy.txt` | Permissions required for SonarQube infrastructure provisioning |
| `SonarQube-SSM-Session-Access-policy.txt` | Supports Systems Manager session access to the SonarQube instance |

## Security Principles

- Apply the principle of least privilege.
- Avoid unnecessary administrative permissions.
- Restrict resource access wherever supported.
- Use AWS Systems Manager instead of exposing management ports publicly.
- Review IAM permissions before attaching policies to roles or users.

## Important

These files document the IAM policies used in this project. Review their permissions and resource scopes before reuse in another AWS account or environment.
