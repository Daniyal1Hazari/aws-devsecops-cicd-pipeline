# AWS DevSecOps CI/CD Pipeline — Architecture

## 1. Project Overview

This project demonstrates a secure CI/CD pipeline built using AWS, Jenkins, SonarQube, Docker, Amazon ECR, and GitHub.

The pipeline automates Java application compilation, unit testing, code-quality analysis, Docker image creation, image publishing, deployment, health verification, and rollback.

The infrastructure uses private EC2 instances, with administrative access through AWS Systems Manager (SSM).

## 2. Architecture Diagram

```mermaid
flowchart TD
    A[Developer] -->|Push source code| B[GitHub Repository]
    B -->|SCM Polling| C[Jenkins Controller]

    subgraph AWS["AWS VPC - 10.20.0.0/16"]
        subgraph PRIVATE["Private Infrastructure"]
            C[Jenkins Controller EC2]
            C --> D[Jenkins Agent EC2]

            D --> E[Maven Build]
            E --> F[JUnit Unit Tests]
            F --> G[JaCoCo Coverage]
            G --> H[SonarQube Analysis]

            H --> I{Quality Gate}
            I -->|Passed| J[Docker Image Build]
            I -->|Failed| X[Pipeline Failure]

            J --> K[Amazon ECR Private Repository]
            K --> L[Pull Versioned Docker Image]
            L --> M[Deploy Java Application]

            M --> N[Application Health Check]
            N -->|Healthy| O[Deployment Successful]
            N -->|Unhealthy| P[Rollback to Previous Image]
            P --> Q[Rollback Health Verification]

            H -.-> R[PostgreSQL Database]
        end

        S[AWS Systems Manager] -.->|Private administration| C
        S -.->|Private administration| D
        S -.->|Private administration| H
    end
```

## 3. Pipeline Workflow

1. **Source code management:** Application source code is maintained in GitHub.
2. **Source retrieval:** Jenkins retrieves repository changes using configured SCM polling.
3. **Build:** Maven compiles the Java application and resolves dependencies.
4. **Unit testing:** JUnit executes automated unit tests.
5. **Code coverage:** JaCoCo generates code coverage reports.
6. **Static code analysis:** SonarQube analyzes the application source code.
7. **Quality Gate:** The pipeline checks the SonarQube Quality Gate before proceeding.
8. **Docker build:** Jenkins builds a Docker image after successful quality validation.
9. **Image publishing:** The versioned Docker image is pushed to the private Amazon ECR repository.
10. **Deployment:** The Jenkins Agent pulls and deploys the image on its EC2 environment.
11. **Health verification:** The deployment script checks the application's `/health` endpoint.
12. **Rollback:** If deployment health verification fails, the script attempts to restore the previous working image.

## 4. AWS Infrastructure

| Component | Configuration / Purpose |
|---|---|
| AWS Region | Asia Pacific (Mumbai) — `ap-south-1` |
| VPC | `10.20.0.0/16` |
| Private Subnet | `10.20.1.0/24` |
| Jenkins Controller | Private EC2 instance |
| Jenkins Agent | Private EC2 instance |
| SonarQube | Private EC2 instance |
| Database | PostgreSQL for SonarQube |
| Container Registry | Private Amazon ECR |
| Administration | AWS Systems Manager |
| Deployment | Docker on Jenkins Agent EC2 |

## 5. Security Implementation

- Jenkins Controller and Agent are deployed on private EC2 instances.
- Jenkins administration uses AWS Systems Manager.
- SonarQube is hosted within private infrastructure.
- Amazon ECR stores Docker images in a private repository.
- AWS IAM permissions are used for ECR authentication and image operations.
- The application container has configured CPU and memory limits.
- The application is bound to localhost on port `8080`.
- Deployment scripts include health verification and
