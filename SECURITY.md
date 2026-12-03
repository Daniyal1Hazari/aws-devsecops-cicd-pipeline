# Security Policy

## 1. Project Security

This repository demonstrates an AWS-based DevSecOps CI/CD pipeline with an emphasis on secure infrastructure, controlled access, and deployment reliability.

Security-related practices include:

- Private AWS infrastructure for Jenkins and SonarQube.
- AWS Systems Manager for administrative access.
- IAM role-based authentication for AWS services.
- Repository-scoped Amazon ECR permissions.
- No hardcoded AWS access keys in deployment scripts.
- Docker CPU and memory resource limits.
- Application deployment health checks.
- Rollback to a previous working container image.

## 2. Supported Project

This repository is a portfolio and educational project.

The `main` branch represents the documented project implementation. No production support or guaranteed response time is provided.

## 3. Reporting a Security Vulnerability

Please do not publish credentials, access tokens, private keys, or exploitable vulnerability details in public issues.

For a suspected security vulnerability, use GitHub's private vulnerability reporting feature if it is enabled for this repository.

If private reporting is unavailable, contact the repository owner privately through an appropriate channel before sharing sensitive technical details.

## 4. Security Recommendations

Anyone reusing this project should:

1. Create their own AWS account resources and IAM roles.
2. Never commit AWS credentials, passwords, tokens, or private keys.
3. Store secrets in an approved secrets-management solution.
4. Restrict security group access to trusted sources.
5. Keep Jenkins and SonarQube administration interfaces private.
6. Review IAM permissions before deployment.
7. Validate scripts in a non-production environment.
8. Maintain backups before changing infrastructure.
9. Review Docker images and dependencies before production use.
10. Monitor AWS resources and review access logs.

## 5. Disclaimer

This project is provided for educational and portfolio purposes. Its configurations and scripts must be reviewed, tested, and adapted before use in production environments.
