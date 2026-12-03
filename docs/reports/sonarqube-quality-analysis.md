# SonarQube Code Quality Analysis Report

## 1. Objective

This document describes the integration of SonarQube into the AWS DevSecOps CI/CD pipeline.

SonarQube is used to perform static code analysis and evaluate the Java application's code quality before Docker image creation and deployment.

## 2. Architecture

The integration follows this workflow:

1. Jenkins checks out the source code.
2. Maven compiles the application and executes unit tests.
3. JaCoCo generates the code coverage report.
4. SonarScanner submits the source code and analysis data to SonarQube.
5. SonarQube processes the analysis.
6. Jenkins waits for the Quality Gate result.
7. The pipeline proceeds to Docker image creation only when the Quality Gate passes.

## 3. Configuration

| Setting | Configured value |
|---|---|
| Jenkins job | `sonarqube-analysis-test` |
| SonarQube connection name | `SonarQube-Server` |
| SonarQube server URL | `http://10.20.1.90:9000` |
| Sonar project key | `sonarqube-analysis-test` |
| Scanner tool | `SonarScanner` |
| Source directory | `src` |
| Compiled classes | `target/classes` |
| Coverage report | `target/site/jacoco/jacoco.xml` |

The SonarQube server was hosted on private AWS infrastructure.

## 4. Quality Gate Integration

The Jenkins scanner configuration includes:

```text
sonar.qualitygate.wait=true
```

This instructs the scanner to wait for the Quality Gate result.

The pipeline uses the result as a condition before proceeding to Docker image creation.

A failed Quality Gate prevents the normal pipeline from proceeding to the subsequent packaging and deployment stages.

## 5. Recorded Validation

The recorded successful pipeline execution showed:

| Validation | Result |
|---|---|
| Source analysis | Completed |
| SonarQube processing | Completed |
| Quality Gate | Passed |
| Jenkins integration | Successful |
| Pipeline continuation | Successful |

## 6. Security Considerations

- SonarQube was hosted on a private EC2 instance.
- Administrative access used AWS Systems Manager.
- Jenkins used a configured credential for SonarQube authentication.
- Authentication tokens and passwords must not be committed to GitHub.
- SonarQube should not be exposed publicly without an approved security design.

## 7. Evidence

Store relevant screenshots in:

```text
docs/screenshots/
```

Recommended evidence:

- SonarQube project dashboard
- Quality Gate passed result
- Code analysis overview
- Coverage report
- Jenkins SonarQube analysis console output

## 8. Conclusion

SonarQube was successfully integrated into the Jenkins CI/CD pipeline. The recorded execution demonstrated successful static code analysis and a passed Quality Gate before Docker image publishing and deployment.

The documented results represent the project execution evidence and do not imply that the temporary AWS infrastructure remains active.
