# Application Deployment Guide

## 1. Overview

This document describes the Docker-based deployment process implemented in the AWS DevSecOps CI/CD project.

The Jenkins Agent builds and publishes the application image to a private Amazon ECR repository and deploys the versioned image to its EC2 environment.

## 2. Deployment Architecture

```text
GitHub Repository
       |
       v
Jenkins Pipeline
       |
       v
Docker Image Build
       |
       v
Amazon ECR
       |
       v
Jenkins Agent EC2
       |
       v
Docker Container
       |
       v
Application Health Check
       |
       v
Successful Deployment / Rollback
```

## 3. Container Registry

| Configuration | Value |
|---|---|
| AWS Region | `ap-south-1` |
| AWS Account | `769455123537` |
| Registry | `769455123537.dkr.ecr.ap-south-1.amazonaws.com` |
| Repository | `aws-devsecops-cicd-pipeline` |
| Image tag format | `build-${BUILD_NUMBER}` |
| Registry visibility | Private |

## 4. Docker Image Build and Publishing

The pipeline performs these operations:

1. Builds the Docker image from the application source.
2. Assigns a unique build-number tag.
3. Authenticates with Amazon ECR using AWS CLI and IAM permissions.
4. Pushes the image to the private ECR repository.

Example image reference:

```text
769455123537.dkr.ecr.ap-south-1.amazonaws.com/aws-devsecops-cicd-pipeline:build-14
```

## 5. Deployment Configuration

The deployment script runs the application as a Docker container.

| Setting | Configuration |
|---|---|
| Container name | `devsecops-java-app` |
| Host binding | `127.0.0.1:8080` |
| Container port | `8080` |
| Memory limit | `512m` |
| CPU limit | `0.5` |
| Restart policy | `unless-stopped` |

The application is bound to localhost rather than directly exposed through a public interface.

## 6. Deployment Health Check

After starting the container, the deployment script checks the application health endpoint.

```bash
curl -fsS http://127.0.0.1:8080/health
```

Expected healthy response:

```json
{
  "status": "UP"
}
```

The deployment is considered successful when the health check returns the expected healthy response.

## 7. Rollback

If the newly deployed application fails health verification, the deployment script attempts to restore the previously working Docker image.

The recovery process includes:

- Restoring the previous image.
- Recreating the application container.
- Checking application health after restoration.

See [Rollback Testing Report](../reports/rollback-testing.md) for the recorded test.

## 8. Operational Security

- Use IAM roles instead of hardcoded AWS credentials.
- Keep Amazon ECR private.
- Never commit access tokens, passwords, or private keys.
- Keep Docker resource limits configured.
- Review container logs and health status after deployment.
- Restrict application access according to the intended network design.

## 9. Conclusion

The project demonstrated automated Docker image publishing, deployment, application health verification, and rollback using Jenkins and Amazon ECR.

This guide documents the implemented project configuration. It is not a live deployment instruction for infrastructure that may have been terminated.
