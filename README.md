# AWS DevSecOps CI/CD Pipeline

A secure, automated CI/CD pipeline built using **AWS, Jenkins, SonarQube, Docker, Amazon ECR, and GitHub**.

This project demonstrates automated Java application building, unit testing, code-quality analysis, container image publishing, deployment, health verification, rollback, and AWS cost-conscious infrastructure management.

---

## Project Overview

This project implements an automated DevSecOps CI/CD pipeline using private AWS infrastructure.

Jenkins orchestrates the pipeline, Maven builds the Java application, JUnit executes unit tests, JaCoCo generates coverage reports, and SonarQube evaluates code quality.

After a successful Quality Gate, Jenkins builds a Docker image and pushes it to a private Amazon ECR repository. The Jenkins Agent deploys the versioned image and verifies application health.

The deployment script also implements rollback logic to restore the previous working image when deployment health verification fails.

The project additionally demonstrates private infrastructure management, IAM-based access, AWS Systems Manager administration, Docker resource limits, and cost-conscious resource lifecycle practices.

## Architecture

```mermaid
flowchart TD
    A[Developer] -->|Source Code| B[GitHub Repository]
    B -->|SCM Polling| C[Jenkins Controller]

    subgraph AWS["AWS VPC - 10.20.0.0/16"]
        subgraph PRIVATE["Private Infrastructure"]
            C --> D[Jenkins Agent]

            D --> E[Maven Build]
            E --> F[JUnit Tests]
            F --> G[JaCoCo Coverage]
            G --> H[SonarQube Analysis]

            H --> I{Quality Gate}
            I -->|Passed| J[Docker Build]
            I -->|Failed| X[Pipeline Failure]

            J --> K[Amazon ECR]
            K --> L[Docker Image Pull]
            L --> M[Application Deployment]

            M --> N[Health Check]
            N -->|Healthy| O[Deployment Successful]
            N -->|Unhealthy| P[Rollback]
            P --> Q[Previous Image Restored]

            H -.-> R[PostgreSQL Database]
        end

        S[AWS Systems Manager] -.->|Private Administration| C
        S -.->|Private Administration| D
        S -.->|Private Administration| H
    end
```

## Technology Stack

| Category | Technology |
|---|---|
| Cloud Platform | Amazon Web Services |
| Source Control | GitHub |
| CI/CD | Jenkins |
| Programming Language | Java 21 |
| Build Tool | Apache Maven |
| Unit Testing | JUnit 5 |
| Code Coverage | JaCoCo |
| Static Code Analysis | SonarQube |
| Containerization | Docker |
| Container Registry | Amazon ECR |
| Compute | Amazon EC2 |
| Networking | Amazon VPC, Private Subnet |
| Database | PostgreSQL |
| Administration | AWS Systems Manager |
| Access Management | AWS IAM |

## CI/CD Pipeline Workflow

1. **Source Code Management:** Application source code is maintained in GitHub.
2. **Source Retrieval:** Jenkins retrieves repository changes through configured SCM polling.
3. **Build:** Maven compiles the Java application.
4. **Unit Testing:** JUnit executes automated unit tests.
5. **Code Coverage:** JaCoCo generates coverage reports.
6. **Static Code Analysis:** SonarQube analyzes the source code.
7. **Quality Gate:** Jenkins waits for the SonarQube Quality Gate result.
8. **Docker Build:** Jenkins creates a Docker image after successful quality validation.
9. **Image Publishing:** The versioned image is pushed to private Amazon ECR.
10. **Deployment:** The Jenkins Agent deploys the Docker image.
11. **Health Verification:** The application health endpoint is checked.
12. **Rollback:** The deployment script attempts to restore the previous working image if health verification fails.

## AWS Infrastructure

The project infrastructure was deployed in the AWS Mumbai region (`ap-south-1`).

| Component | Configuration |
|---|---|
| AWS Region | `ap-south-1` |
| VPC CIDR | `10.20.0.0/16` |
| Private Subnet | `10.20.1.0/24` |
| Jenkins Controller | Private EC2 |
| Jenkins Agent | Private EC2 |
| SonarQube | Private EC2 |
| Database | PostgreSQL |
| Container Registry | Private Amazon ECR |
| Administration | AWS Systems Manager |

### Infrastructure Security

- Jenkins Controller and Agent were hosted on private EC2 instances.
- SonarQube was hosted within private infrastructure.
- Administrative access used AWS Systems Manager.
- Jenkins and SonarQube web interfaces were not intended to be publicly exposed.
- IAM roles were used for AWS service authentication.
- ECR permissions were scoped to the project repository where applicable.
- Docker containers used configured CPU and memory limits.
- The application was bound to localhost on port `8080`.

## IAM and Access Management

AWS IAM was used to provide controlled access to AWS services and infrastructure.

The Jenkins Agent used the `jenkins-agent-ssm-role` IAM role for its configured AWS-related operations.

The repository maintains a dedicated directory for organizing the IAM policy documents used during the project.

### IAM Policy Directory

The policy documents are maintained in:

`iam/policies/`

| Policy File | Purpose |
|---|---|
| [EC2-Network-ReadOnly-Policy.txt](iam/policies/EC2-Network-ReadOnly-Policy.txt) | Read-only access to EC2 and network-related resources |
| [Jenkins-Agent-ECR-Push-policy.txt](iam/policies/Jenkins-Agent-ECR-Push-policy.txt) | Amazon ECR authentication and image push/pull permissions for the Jenkins Agent |
| [Jenkins-SSM-PortForwarding-Policy.txt](iam/policies/Jenkins-SSM-PortForwarding-Policy.txt) | Systems Manager port forwarding access |
| [SonarQube-EC2-Launch-policy.txt](iam/policies/SonarQube-EC2-Launch-policy.txt) | Permissions associated with launching the SonarQube EC2 instance |
| [SonarQube-Provisioning-Policy.txt](iam/policies/SonarQube-Provisioning-Policy.txt) | SonarQube infrastructure provisioning permissions |
| [SonarQube-SSM-Session-Access-policy.txt](iam/policies/SonarQube-SSM-Session-Access-policy.txt) | Systems Manager session access to the SonarQube instance |

For additional information, see:

- [IAM Policy Directory](iam/policies/README.md)
- [IAM and ECR Permissions Documentation](docs/security/iam-ecr-permissions.md)

### Security Principles

- Apply the principle of least privilege.
- Avoid unnecessary administrative permissions.
- Restrict resource access wherever supported.
- Use AWS Systems Manager for private infrastructure administration.
- Scope ECR repository permissions to the required resources wherever possible.
- Review IAM policies before attaching them to roles or users.

**Security note:** These policy documents are project references. Review their permissions, resource ARNs, account IDs, and region before reusing them in another AWS environment. Do not assume every policy is attached to the same IAM role.

## AWS Cost Optimization

Cost optimization was considered during the design and operation of the AWS DevSecOps environment.

### Implemented Cost-Conscious Practices

- **EC2 Right-Sizing:** Selected EC2 instance types according to workload requirements.
- **Docker Resource Limits:** Configured application container limits of 512 MB memory and 0.5 CPU.
- **Private Infrastructure:** Used controlled private infrastructure rather than unnecessarily exposing administrative services.
- **Temporary Lab Environment:** Used AWS infrastructure for implementation, testing, and evidence collection.
- **Resource Lifecycle Management:** Planned infrastructure cleanup after project completion and evidence collection.
- **Versioned Docker Images:** Used build-number-based image tags to identify deployments and support rollback.
- **Resource Monitoring:** Considered infrastructure utilization when selecting and managing compute resources.

### Further Cost Optimization Opportunities

The following improvements can be considered for future deployments:

- AWS Budgets and billing alerts.
- EC2 scheduling for non-production environments.
- Amazon ECR lifecycle policies to remove obsolete images.
- CloudWatch monitoring for resource utilization.
- Review of NAT Gateway hourly and data processing charges.
- Evaluation of EC2 purchasing options based on workload duration.

**Note:** These practices and opportunities demonstrate cost awareness. No measured percentage or monetary savings are claimed because a before-and-after cost analysis was not performed.

For the detailed strategy and recommendations, see the [AWS Cost Optimization Guide](docs/cost-optimization/aws-cost-optimization.md).

## Validation Results

The recorded successful Jenkins pipeline execution (Build #12) demonstrated:

| Validation | Recorded Result |
|---|---|
| Maven Build | Successful |
| JUnit Unit Tests | 3 passed, 0 failures |
| JaCoCo Report | Generated |
| SonarQube Quality Gate | Passed |
| Docker Image Build | Successful |
| Amazon ECR Push | Successful |
| Application Deployment | Successful |
| Application Health | `UP` |

A later deployment verification confirmed the application running with image tag `build-14`.

## Application Health Check

The application exposes a health endpoint:

```bash
curl -fsS http://127.0.0.1:8080/health
```

Expected response:

```json
{
  "status": "UP"
}
```

## Deployment and Rollback

The deployment script performs the following operations:

1. Authenticates with Amazon ECR.
2. Pulls the versioned Docker image.
3. Preserves information about the previous working image.
4. Replaces the existing application container.
5. Applies Docker resource limits and application environment variables.
6. Checks application health.
7. Attempts rollback if health verification fails.

Deployment automation is maintained in:

`scripts/deployment-and-rollback.sh`

### Rollback Test

An intentional deployment failure was simulated using an invalid image tag.

The recorded test demonstrated:

- Detection of unsuccessful deployment.
- Rollback initiation.
- Restoration of the previous working image.
- Successful post-rollback health verification.

The rollback test's Jenkins build was intentionally expected to fail because it simulated an unsuccessful deployment. This was a recovery test, not a normal successful pipeline execution.

## Repository Structure

```text
aws-devsecops-cicd-pipeline/
│
├── .gitignore
├── README.md
├── SECURITY.md
├── Dockerfile
├── pom.xml
│
├── src/
│   └── Hello.java
│
├── tests/
│   └── HelloTest.java
│
├── scripts/
│   └── deployment-and-rollback.sh
│
├── iam/
│   └── policies/
│       ├── EC2-Network-ReadOnly-Policy.txt
│       ├── Jenkins-Agent-ECR-Push-policy.txt
│       ├── Jenkins-SSM-PortForwarding-Policy.txt
│       ├── README.md
│       ├── SonarQube-EC2-Launch-policy.txt
│       ├── SonarQube-Provisioning-Policy.txt
│       └── SonarQube-SSM-Session-Access-policy.txt
│
└── docs/
    ├── architecture/
    │   └── architecture.md
    │
    ├── screenshots/
    │   └── README.md
    │
    ├── reports/
    │   ├── pipeline-validation.md
    │   ├── rollback-testing.md
    │   └── sonarqube-quality-analysis.md
    │
    ├── deployment/
    │   └── deployment-guide.md
    │
    ├── infrastructure/
    │   └── aws-infrastructure.md
    │
    ├── security/
    │   └── iam-ecr-permissions.md
    │
    └── cost-optimization/
        └── aws-cost-optimization.md
```

## Project Documentation

| Document | Description |
|---|---|
| [Architecture](docs/architecture/architecture.md) | Architecture and pipeline workflow |
| [Screenshot Evidence](docs/screenshots/README.md) | Screenshot evidence organization |
| [Pipeline Validation](docs/reports/pipeline-validation.md) | Recorded pipeline execution results |
| [Rollback Testing](docs/reports/rollback-testing.md) | Rollback validation |
| [SonarQube Analysis](docs/reports/sonarqube-quality-analysis.md) | Code quality integration |
| [Deployment Guide](docs/deployment/deployment-guide.md) | Docker deployment process |
| [AWS Infrastructure](docs/infrastructure/aws-infrastructure.md) | AWS resources and networking |
| [IAM Security Documentation](docs/security/iam-ecr-permissions.md) | IAM roles and ECR permissions |
| [IAM Policy Directory](iam/policies/README.md) | IAM policy organization |
| [AWS Cost Optimization](docs/cost-optimization/aws-cost-optimization.md) | Cloud cost management and optimization practices |

## Key Learning Outcomes

- Designing an AWS-based DevSecOps CI/CD architecture.
- Configuring Jenkins Controller and Agent.
- Automating Java builds using Maven.
- Integrating JUnit testing and JaCoCo coverage.
- Implementing SonarQube static code analysis.
- Enforcing Quality Gate validation.
- Building and publishing Docker images to Amazon ECR.
- Using AWS IAM roles for service access.
- Working with private AWS networking and SSM administration.
- Implementing deployment health checks and rollback.
- Applying Docker resource limits.
- Understanding AWS cost optimization and resource lifecycle management.

## Project Scope

This implementation focuses on CI/CD automation, static code analysis, containerization, deployment, rollback, and AWS infrastructure management.

The following tools and activities were intentionally excluded from this project:

- Gitleaks
- OWASP Dependency-Check
- Trivy
- SBOM generation
- OWASP ZAP / DAST

## Project Status

The project implementation, validation exercises, and evidence collection were completed during the project exercise.

The AWS infrastructure was created for implementation and testing and may no longer be running. This repository serves as the source-code, configuration, documentation, and implementation-evidence record of the project.

---

**Repository:** [Daniyal1Hazari/aws-devsecops-cicd-pipeline](https://github.com/Daniyal1Hazari/aws-devsecops-cicd-pipeline)

**Author:** Daniyal Hazari
