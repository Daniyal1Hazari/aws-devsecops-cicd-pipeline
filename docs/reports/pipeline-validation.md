# CI/CD Pipeline Validation Report

## 1. Objective

The objective of this validation is to verify that the AWS DevSecOps CI/CD pipeline can build, test, analyze, package, publish, deploy, and validate a Java application.

## 2. Pipeline Components

| Component | Purpose |
|---|---|
| GitHub | Source code management |
| Jenkins | CI/CD orchestration |
| Maven | Application build |
| JUnit | Automated unit testing |
| JaCoCo | Code coverage reporting |
| SonarQube | Static code analysis |
| Docker | Application containerization |
| Amazon ECR | Private container image registry |
| AWS EC2 | Application deployment environment |

## 3. Validation Workflow

1. Jenkins retrieves the application source code from GitHub.
2. Maven compiles the Java application.
3. JUnit executes automated unit tests.
4. JaCoCo generates the code coverage report.
5. SonarQube analyzes the source code.
6. The SonarQube Quality Gate is evaluated.
7. Docker builds the application image.
8. Jenkins authenticates with Amazon ECR using AWS IAM permissions.
9. The versioned image is pushed to the private ECR repository.
10. The deployment script deploys the application container.
11. The application health endpoint is checked.

## 4. Recorded Validation Results

The project recorded a successful full pipeline execution in Jenkins Build #12.

| Validation | Recorded result |
|---|---|
| Maven build | Successful |
| JUnit tests | 3 passed, 0 failures |
| JaCoCo report | Generated |
| SonarQube Quality Gate | Passed |
| Docker image build | Successful |
| Amazon ECR push | Successful |
| Application deployment | Successful |
| Health endpoint | `{"status":"UP"}` |

A later deployment verification also confirmed that the application container was running with image tag `build-14`.

## 5. Application Health Verification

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

## 6. Pipeline Trigger Configuration

Jenkins SCM polling was configured with:

```text
H/1 * * * *
```

This configures periodic source-control polling. Automatic GitHub webhook triggering was not independently verified and is not claimed as a completed feature.

## 7. Evidence

Supporting evidence should be placed in:

```text
docs/screenshots/
```

Recommended evidence includes Jenkins successful build output, JUnit results, SonarQube Quality Gate, ECR image tags, deployment verification, and application health response.

## 8. Conclusion

The recorded execution demonstrates successful integration of application building, automated testing, code-quality validation, Docker image publishing, deployment, and health verification.

The results documented here refer to the recorded project executions and should not be interpreted as a guarantee of current AWS infrastructure availability.
