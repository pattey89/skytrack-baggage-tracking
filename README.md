
# SkyTrack — AWS Cloud & DevOps Project

## Project Overview

SkyTrack is an airline baggage tracking application designed
to demonstrate AWS cloud infrastructure, infrastructure
automation, containerization, CI/CD, networking, and security.

The primary focus is building a secure, scalable cloud
deployment environment using modern DevOps practices.

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Docker | Application containerization |
| GitHub Actions | Continuous integration |
| Trivy | Vulnerability and security scanning |
| Amazon ECR | Container image registry |
| Amazon VPC | Network isolation |
| AWS IAM | Identity and access management |
| AWS KMS | Encryption key management |
| Amazon S3 | Terraform remote state |
| Amazon CloudWatch | Logging and monitoring |
| Python Flask | Baggage tracking API |
| Pytest | Automated application testing |

## Implemented Infrastructure

- Custom VPC with CIDR 10.0.0.0/16
- Two public and two private subnets across two Availability Zones
- Internet Gateway and NAT Gateway
- Public and private route tables
- Restricted security group rules
- S3 and DynamoDB gateway endpoints
- ECR API, ECR Docker, and CloudWatch Logs interface endpoints
- VPC Flow Logs
- Amazon ECR repository with immutable image tags
- Encrypted and versioned Terraform remote state
- Customer-managed KMS key with automatic rotation
- Native Terraform state locking

## Security Implementation

- Multi-stage Docker builds
- Non-root container execution
- Minimal Alpine-based runtime image
- Restricted outbound network connectivity
- Private AWS service connectivity
- Terraform state encryption using AWS KMS
- S3 public access blocking
- Container vulnerability and secret scanning
- Infrastructure misconfiguration scanning
- Sensitive Terraform configuration excluded from Git

## CI Pipeline

GitHub Actions automatically performs:

1. Repository checkout
2. Python environment configuration
3. Dependency installation
4. Seven automated Pytest tests
5. Docker image build
6. Trivy vulnerability and secret scanning

The security job runs after successful application testing.
Detected HIGH or CRITICAL vulnerabilities fail the security
job.

Terraform validation and infrastructure security scanning
are currently performed locally.

## Terraform Validation

Infrastructure validation commands:

```bash
terraform -chdir=terraform fmt -recursive -check
terraform -chdir=terraform validate
terraform -chdir=terraform plan -var="enable_nat_gateway=true"
```

Infrastructure security scanning:

```bash
trivy config terraform/
```

## Terraform Remote State

The project uses an S3 backend with KMS encryption,
versioning, and native state locking.

The backend infrastructure must be provisioned before
initializing the main infrastructure.

Copy the backend configuration template:

```bash
cp terraform/backend.hcl.example terraform/backend.hcl
```

Replace the placeholders with your own S3 bucket name
and KMS key ARN.

Initialize Terraform:

```bash
terraform -chdir=terraform init -backend-config=backend.hcl
```

The local backend configuration must not be committed.

## Engineering Results

- Seven automated application tests passed.
- Nine local API validation checks passed.
- Container disk size reduced from approximately
  247 MB to 102 MB.
- Zero HIGH or CRITICAL vulnerabilities detected in
  the validated v8 container image.
- Zero misconfigurations detected in the final
  Terraform source security scan.
- GitHub Actions workflow completed successfully
  following infrastructure publication.

Scan results reflect the versions and vulnerability
databases available at the time of validation.

## Project Roadmap

- [x] Flask API implementation
- [x] Docker containerization
- [x] GitHub Actions CI
- [x] Container security hardening
- [x] AWS networking and Terraform
- [x] Amazon ECR and infrastructure security
- [ ] Amazon ECS Fargate and Application Load Balancer
- [ ] Amazon DynamoDB integration
- [ ] Automated CD pipeline using GitHub OIDC
- [ ] Application monitoring and alerting
- [ ] End-to-end deployment validation

## Current Limitations

- Application data is currently stored in memory.
- ECS deployment and application persistence are pending.
- Private endpoint connectivity must be validated
  with running ECS tasks.
- NAT Gateway and interface endpoints currently
  introduce single-AZ dependencies.
- Production HTTPS configuration is pending.
- AWS infrastructure resources may incur ongoing charges.

## Project Status

In active development.

This project demonstrates hands-on AWS cloud engineering,
infrastructure automation, DevOps, security remediation,
and technical troubleshooting.
