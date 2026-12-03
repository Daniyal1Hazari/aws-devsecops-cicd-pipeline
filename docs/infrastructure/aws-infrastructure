# AWS Infrastructure Documentation

## 1. Overview

The project infrastructure was deployed on Amazon Web Services (AWS) in the Mumbai region.

The architecture used private EC2 instances for Jenkins Controller, Jenkins Agent, and SonarQube. AWS Systems Manager was used for administrative access.

## 2. AWS Configuration

| Resource | Configuration |
|---|---|
| AWS Region | `ap-south-1` |
| VPC ID | `vpc-09b850a6d41a9871c` |
| VPC CIDR | `10.20.0.0/16` |
| Private Subnet ID | `subnet-0a415b51adcb23abe` |
| Subnet CIDR | `10.20.1.0/24` |
| Availability Zone | `ap-south-1a` |

## 3. EC2 Instances

| Component | Instance ID | Private IP | Instance Type |
|---|---|---|---|
| Jenkins Controller | `i-0225cc0183411717f` | `10.20.1.4` | `t3.large` |
| Jenkins Agent | `i-0df182628d2aa2ec8` | `10.20.1.119` | `t3.medium` |
| SonarQube | `i-0d4552f76a0ab75a0` | `10.20.1.90` | `t3.large` |

All three instances were configured without public IP addresses.

## 4. Infrastructure Components

### Jenkins Controller

- Hosted on a private EC2 instance.
- Managed Jenkins pipeline execution.
- Used AWS Systems Manager for administrative access.
- Configured with zero build executors.

### Jenkins Agent

- Hosted on a separate private EC2 instance.
- Connected to the Jenkins Controller.
- Executed Maven, testing, SonarScanner, Docker, and deployment operations.
- Used an IAM role for AWS ECR access.

### SonarQube

- Hosted on a private EC2 instance.
- Used PostgreSQL as its database.
- Integrated with Jenkins for static code analysis and Quality Gate evaluation.

### Amazon ECR

- Used as the private Docker image registry.
- Stored versioned application images.
- Used IAM permissions for image authentication and publishing.

## 5. Network Architecture

The infrastructure used the following network configuration:

- VPC CIDR: `10.20.0.0/16`
- Private subnet: `10.20.1.0/24`
- Availability Zone: `ap-south-1a`
- NAT Gateway for outbound connectivity where required.
- Private EC2 instances without public IP addresses.

## 6. Administrative Access

AWS Systems Manager was used to administer the private infrastructure.

Jenkins and SonarQube were accessed through approved private connectivity and SSM port forwarding rather than direct public web exposure.

## 7. IAM and Security

- Jenkins Agent used an IAM role for Amazon ECR operations.
- ECR permissions were scoped to the project repository where applicable.
- Jenkins and SonarQube were kept within private infrastructure.
- Application deployment used localhost binding.
- Docker container resource limits were configured.
- Credentials and authentication tokens were not intended to be stored in the public repository.

## 8. Infrastructure Lifecycle

The AWS infrastructure was created for project implementation, testing, and evidence collection.

The deployment resources may be terminated after the project exercise. This repository documents the recorded configuration and does not claim that the infrastructure is currently running.

Before recreating the environment, review current AWS pricing, IAM permissions, networking requirements, and service availability.

## 9. Conclusion

The infrastructure demonstrates a private AWS environment for implementing a Jenkins-based DevSecOps CI/CD pipeline, with separate build and analysis components, private image storage, and controlled administrative access.
