# AWS Cost Optimization Strategy

## 1. Introduction

Cost optimization is an important part of cloud infrastructure management.

This document describes the cost-conscious design practices used in the AWS DevSecOps CI/CD Pipeline project and identifies additional opportunities to reduce infrastructure expenses.

The project was implemented using Amazon EC2, VPC, AWS Systems Manager, Amazon ECR, Jenkins, SonarQube, Docker, and PostgreSQL in the AWS Mumbai region (`ap-south-1`).

The objective was to balance infrastructure requirements, application performance, security, and operational costs.

## 2. Cost Optimization Objectives

- Avoid unnecessary infrastructure provisioning.
- Select compute resources according to workload requirements.
- Control Docker container resource consumption.
- Avoid keeping temporary lab infrastructure running unnecessarily.
- Manage container image storage efficiently.
- Monitor AWS resource utilization and billing.
- Maintain security while optimizing infrastructure expenses.

## 3. Implemented Cost-Conscious Practices

### 3.1 EC2 Right-Sizing

Separate EC2 instances were used for Jenkins Controller, Jenkins Agent, and SonarQube.

Instance configurations were selected according to the roles and workload requirements of these services.

The project used:

| Component | Instance Type |
|---|---|
| Jenkins Controller | `t3.large` |
| Jenkins Agent | `t3.medium` |
| SonarQube | `t3.large` |

Right-sizing should be reviewed periodically using CPU, memory, and workload utilization rather than selecting larger instances without a demonstrated need.

### 3.2 Docker Resource Limits

The deployed application container used resource limits to control its consumption.

| Resource | Configuration |
|---|---|
| Memory | `512m` |
| CPU | `0.5` |
| Restart Policy | `unless-stopped` |

These settings help prevent the application container from consuming unlimited host resources.

### 3.3 Temporary Infrastructure Lifecycle

The AWS environment was used for implementation, testing, and evidence collection.

A cost-conscious lifecycle approach includes:

1. Provision resources for the project.
2. Complete implementation and testing.
3. Capture required evidence and screenshots.
4. Back up required configuration and project files.
5. Review dependencies and resource ownership.
6. Terminate temporary resources when no longer required.
7. Verify that no unnecessary billable resources remain.

Resource cleanup must be performed carefully to avoid deleting unrelated infrastructure or required data.

### 3.4 Private Infrastructure

Jenkins Controller, Jenkins Agent, and SonarQube were deployed without public IP addresses.

AWS Systems Manager was used for administration.

This design provides controlled administrative access and avoids the need to expose management interfaces directly to the public internet.

Private networking is primarily a security design choice; it should not be presented as a guaranteed direct cost reduction.

### 3.5 Amazon ECR Image Management

Docker images were stored in a private Amazon ECR repository.

Build-number-based image tags were used to identify application versions and support rollback.

For long-term environments, ECR lifecycle policies can help remove obsolete images and control storage growth.

## 4. Additional AWS Cost Optimization Opportunities

The following improvements can be considered for future deployments.

### 4.1 EC2 Scheduling

For non-production environments, EC2 instances can be stopped outside development and testing hours.

This reduces compute charges while instances are stopped, although attached storage and other associated resources may continue to incur charges.

### 4.2 Amazon ECR Lifecycle Policies

Configure lifecycle policies to expire older images based on retention requirements.

For example:

- Retain recent successful build images.
- Preserve images required for rollback.
- Expire obsolete untagged images.
- Review lifecycle rules before applying them to production repositories.

### 4.3 AWS Budgets

Configure AWS Budgets to establish monthly spending limits.

Recommended alerts:

- 50% of budget consumed.
- 80% of budget consumed.
- 100% of budget consumed.

Budget alerts help identify unexpected spending before it grows further.

### 4.4 CloudWatch Monitoring

Use Amazon CloudWatch to monitor:

- EC2 CPU utilization.
- Network activity.
- Instance performance.
- Application and infrastructure metrics where configured.

Monitoring helps identify underutilized resources and potential right-sizing opportunities.

### 4.5 NAT Gateway Cost Review

NAT Gateways can incur hourly and data-processing charges.

Review:

- NAT Gateway operating hours.
- Data transfer volume.
- Private subnet routing requirements.
- Whether alternative approved network designs are appropriate.

Do not remove a NAT Gateway without checking its dependencies and outbound connectivity requirements.

### 4.6 Storage Optimization

Review storage consumption across:

- Amazon EBS volumes.
- EBS snapshots.
- Amazon ECR image storage.
- Other retained AWS resources.

Remove unused resources only after confirming that they are not required for backups, recovery, or other workloads.

## 5. Cost Optimization Checklist

| Activity | Purpose |
|---|---|
| EC2 right-sizing | Avoid unnecessary compute capacity |
| EC2 scheduling | Reduce non-production runtime |
| Docker resource limits | Control container resource usage |
| ECR lifecycle policies | Reduce obsolete image storage |
| AWS Budgets | Monitor spending |
| CloudWatch | Identify underutilized resources |
| NAT Gateway review | Understand network costs |
| EBS cleanup | Avoid unused storage charges |
| Infrastructure cleanup | Remove temporary resources safely |

## 6. Security and Cost Balance

Cost optimization should not compromise infrastructure security.

The following principles should be maintained:

- Keep administrative interfaces private.
- Use IAM roles instead of hardcoded AWS credentials.
- Preserve necessary backups before deleting resources.
- Retain Docker images required for recovery.
- Maintain health checks and rollback capability.
- Review resource ownership before cleanup.

## 7. Cost Measurement and Limitations

This project demonstrates cost-conscious infrastructure practices and identifies additional AWS cost optimization opportunities.

A measured financial saving has not been calculated.

To calculate actual savings in a future implementation, compare:

- AWS Cost Explorer billing data before and after optimization.
- EC2 running hours.
- EBS storage consumption.
- NAT Gateway usage.
- ECR storage consumption.
- Monthly total infrastructure expenditure.

A percentage cost reduction should only be claimed after comparing verified billing data under equivalent workload conditions.

## 8. Conclusion

The AWS DevSecOps CI/CD project incorporates resource-conscious infrastructure design, Docker resource limits, private administration, versioned container images, and temporary infrastructure lifecycle management.

Further savings can be explored through EC2 scheduling, ECR lifecycle policies, AWS Budgets, CloudWatch monitoring, and storage optimization.

This approach demonstrates awareness of both technical implementation and the financial responsibilities of operating cloud infrastructure.
