# SkyTrack — AWS Cloud & DevOps Project

## Project Overview

SkyTrack is an airline baggage tracking application designed to demonstrate AWS cloud infrastructure, infrastructure automation, containerization, CI/CD, networking, security, monitoring, and cost optimization.

The primary focus is implementing a secure, scalable cloud architecture using modern DevOps and infrastructure engineering practices.

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Docker | Application containerization |
| GitHub Actions | Continuous integration and deployment |
| Trivy | Vulnerability and security scanning |
| Amazon ECR | Container image registry |
| Amazon ECS | Container orchestration |
| AWS Fargate | Serverless container compute |
| Application Load Balancer | Application traffic distribution |
| Amazon VPC | Network isolation |
| AWS PrivateLink | Private AWS service connectivity |
| VPC Gateway Endpoints | Private S3 and DynamoDB connectivity |
| AWS IAM | Identity and access management |
| AWS KMS | Encryption key management |
| Amazon S3 | Terraform remote state |
| Amazon CloudWatch | Application and network logging |
| Python Flask | Baggage tracking API |
| Pytest | Automated application testing |
| Amazon DynamoDB | Persistent NoSQL data storage |
| Boto3 | Python AWS SDK |
| Moto | Mock AWS services for unit testing |

## Cloud Architecture

SkyTrack runs on Amazon ECS Fargate within private subnets across two Availability Zones.

An internet-facing Application Load Balancer provides controlled application access from a trusted development IP address.

ECS tasks communicate with supported AWS services through VPC endpoints without requiring a NAT Gateway or public IP addresses.

### Application Traffic Flow

Trusted Developer → Application Load Balancer → Private ECS Fargate Task → DynamoDB Gateway Endpoint → DynamoDB

### AWS Service Connectivity

- ECR API endpoint: Container registry authentication and API operations.
- ECR Docker endpoint: Container registry communication.
- S3 gateway endpoint: Container image layer downloads.
- CloudWatch Logs endpoint: Application log delivery.
- DynamoDB gateway endpoint: Private connectivity for persistent baggage storage.

## Implemented Infrastructure

### Networking

- Custom VPC with CIDR 10.0.0.0/16.
- Two public and two private subnets across two Availability Zones.
- Internet Gateway for public subnet connectivity.
- Public and private route tables.
- Restricted security group rules.
- S3 and DynamoDB gateway endpoints.
- ECR API, ECR Docker, and CloudWatch Logs interface endpoints.
- VPC Flow Logs.
- Optional NAT Gateway controlled through Terraform.
- NAT Gateway disabled in the current deployment.
- No default internet route in the private route table.

### Container Infrastructure

- Amazon ECR repository with immutable image tags.
- ECR image scanning on push.
- ECR image lifecycle management.
- Amazon ECS cluster.
- ECS Fargate service.
- ECS task definition.
- Separate ECS execution and application task roles.
- Private task networking with public IP assignment disabled.
- Automated deployment circuit breaker and rollback.
- CloudWatch application log group with seven-day retention.

### Application Load Balancer

- Internet-facing Application Load Balancer across two public subnets.
- HTTP listener on port 80 for controlled development testing.
- Inbound access restricted to a trusted IPv4 /32 CIDR.
- IP-based target group.
- Application traffic forwarded to container port 5000.
- Automated health checks using the /health endpoint.
- ECS inbound traffic restricted to the ALB security group.

### Terraform Remote State

- Amazon S3 remote backend.
- Customer-managed KMS encryption key.
- Automatic KMS key rotation.
- S3 bucket versioning.
- S3 public access blocking.
- Native Terraform state locking.
- Deletion protection for critical backend resources.


## Amazon DynamoDB Integration

### Database Configuration

| Configuration | Value |
|---|---|
| Table name | skytrack-dev-baggage |
| Partition key | bag_tag |
| Partition key type | String |
| Billing mode | PAY_PER_REQUEST |
| Server-side encryption | Enabled |
| Point-in-time recovery | Enabled |
| Deletion protection | Enabled |
| Application access | ECS task role |
| Network connectivity | DynamoDB gateway endpoint |

The Flask application uses Boto3 to access DynamoDB through
private AWS network connectivity.

The ECS task role grants only the required database operations
against the SkyTrack baggage table.

### Application API Operations

| Method | Endpoint | DynamoDB operation | Validated response |
|---|---|---|---|
| POST | /bags | PutItem | HTTP 201 |
| GET | /bags/{bag_tag} | GetItem | HTTP 200 |
| PUT | /bags/{bag_tag}/status | UpdateItem | HTTP 200 |
| GET | /bags | Scan | HTTP 200 |

Application tests use Moto to simulate DynamoDB without
requiring live AWS infrastructure.

Seven automated application tests passed locally.

### Container Security Remediation

The v9 image reported four HIGH and one MEDIUM findings
during ECR scanning.

The image was rebuilt as v10 using updated Alpine packages.

| Security metric | v9 | v10 |
|---|---|---|
| ECR HIGH findings | 4 | 0 |
| ECR MEDIUM findings | 1 | 0 |
| Total reported ECR findings | 5 | 0 |

Trivy reported no HIGH or CRITICAL vulnerabilities in v10,
and a separate image secret scan reported no detected secrets.

These results reflect the scanner coverage and vulnerability
databases available at the time of testing. They do not
guarantee that the image is vulnerability-free.

### Data Persistence Validation

A synthetic baggage record was registered and updated
through the deployed application.

An ECS forced redeployment replaced the original task
with a new task in a different Availability Zone.

| Validation | Result |
|---|---|
| Original baggage record | BAG-30001 |
| Flight | DL2026 |
| Route | ATL to PVD |
| Status before replacement | Loaded |
| Status after replacement | Loaded |
| Original history entries | 2 |
| Retrieved history entries | 2 |
| Original timestamps | Preserved |
| ECS task replacement | Verified |
| Container image digest | Matched published v10 |
| Replacement ALB target | Healthy |
| Observed test-record data loss | None |
| Independent DynamoDB verification | Passed |

The persistence test demonstrates separation of the
application compute layer from persistent database storage.

### Post-Deployment Validation

- All four live DynamoDB operations passed.
- Independent DynamoDB GetItem verification passed.
- NAT-free task startup verified in both Availability Zones.
- ECS replacement task image digest verified.
- ALB target health verified.
- Original baggage status and timestamps preserved.
- CloudWatch log sample contained 20 successful HTTP requests.
- Terraform plan reported no infrastructure changes.
- Local filesystem secret scan returned exit code 0.

The validation demonstrates successful development testing,
not guaranteed zero downtime or production readiness.

## ECS Fargate Configuration

| Configuration | Value |
|---|---|
| Launch type | Fargate |
| Operating system | Linux |
| CPU architecture | X86_64 |
| CPU allocation | 0.25 vCPU |
| Memory allocation | 512 MiB |
| Desired task count | 1 |
| Terraform baseline image | v10 |
| Automated deployment image | Immutable ECR digest |
| Container port | 5000 |
| Network mode | awsvpc |
| Public IP assignment | Disabled |
| Deployment circuit breaker | Enabled |
| Automatic rollback | Enabled |
| Application log retention | 7 days |

## Security Implementation

### Container Security

- Multi-stage Docker builds.
- Non-root container execution.
- Minimal Alpine-based runtime image.
- Removal of unnecessary runtime package management tools.
- Container vulnerability and secret scanning.
- Immutable ECR image tags.

### Network Security

- ECS tasks deployed in private subnets.
- Public IP assignment disabled.
- Restricted ALB access using a configurable IPv4 /32 CIDR.
- ECS inbound traffic restricted to the ALB security group.
- Restricted ECS outbound connectivity.
- Private AWS service connectivity through VPC endpoints.
- VPC Flow Logs for network traffic visibility.

### IAM Security

- Separate ECS execution and application task roles.
- Repository-scoped ECR image retrieval permissions.
- Log-group-scoped CloudWatch logging permissions.
- Table-scoped application task permissions for DynamoDB GetItem, PutItem, UpdateItem, and Scan.

### CI/CD Identity Security

- GitHub OIDC federation with AWS IAM.
- Temporary AWS deployment credentials.
- Immutable repository identifiers in the IAM trust policy.
- Main-branch and STS audience restrictions.
- Repository-scoped ECR permissions.
- Service-scoped ECS deployment permissions.
- Restricted IAM PassRole permissions.
- No static AWS access keys required by the workflow.

### Infrastructure Security

- Terraform state encryption using AWS KMS.
- S3 public access blocking.
- Infrastructure misconfiguration scanning.
- Sensitive Terraform configuration excluded from Git.
- Terraform state files, saved plans, local configuration, and diagnostic logs excluded from version control.

## Automated CI/CD Pipeline

GitHub Actions implements three dependent jobs.

### Application Testing

- Repository checkout.
- Python environment configuration.
- Dependency installation.
- Seven automated Pytest tests.

### Container Security

- Docker runtime image build.
- Trivy vulnerability and secret scanning.
- HIGH and CRITICAL vulnerability blocking.
- Scanned image artifact publication.
- SHA-256 artifact integrity verification.

### Continuous Deployment

- Authenticate to AWS using GitHub OIDC.
- Use temporary AWS credentials.
- Verify and load the scanned Docker image.
- Publish an immutable image to Amazon ECR.
- Resolve the Linux/AMD64 image manifest digest.
- Poll ECR vulnerability scan results.
- Block HIGH and CRITICAL findings.
- Register a new ECS task definition.
- Deploy using the immutable image digest.
- Wait for ECS service stability.
- Verify the expected task definition and rollout state.

Pull requests run testing and security checks without deployment.
Deployment is restricted to eligible main-branch workflow runs.

### ECR Scan Reliability

| Configuration | Value |
|---|---|
| Maximum attempts | 30 |
| Retry interval | 10 seconds |
| Maximum cumulative retry sleep | 290 seconds |
| Unexpected scan errors | Block deployment |
| HIGH or CRITICAL findings | Block deployment |
| Unverified scan results | Block deployment |

AWS API execution time is additional to the retry sleep.

### ECS Deployment Verification Reliability

The deployment pipeline uses bounded polling to accommodate
potential transient ECS service states after deployment.

| Configuration | Value |
|---|---|
| Maximum verification attempts | 12 |
| Retry interval | 10 seconds |
| Maximum cumulative retry sleep | 110 seconds |
| Service verification conditions | 9 |
| Immutable image verification | Required |
| Verification failure | Blocks pipeline success |

Workflow #14 successfully validated ECS revision 5.
All nine service conditions passed on the first attempt.

Independent AWS validation confirmed:

- ECS service ACTIVE with rollout COMPLETED.
- One desired and one running task.
- Zero pending tasks and failed deployment tasks.
- Healthy Application Load Balancer target.
- Application health endpoint returned HTTP 200.
- Original DynamoDB baggage record and history preserved.
- Terraform plan returned no changes.

The retry and timeout branches require additional testing.
AWS API execution time is additional to the retry sleep.

See [INC-004](docs/cicd-troubleshooting.md#inc-004-ecs-deployment-verification-failure)
for investigation and corrective actions.

### Infrastructure and Deployment Ownership

Terraform manages AWS infrastructure.
GitHub Actions manages application deployment revisions.

Terraform lifecycle ignore_changes prevents the ECS service
from reverting automated task definition deployments.

The task definition uses skip_destroy to retain previous
revisions during Terraform resource replacement.

### Deployment Validation

| Validation | Result |
|---|---|
| GitHub Actions workflow | Successful |
| GitHub OIDC authentication | Passed |
| Trivy security gate | Passed |
| ECR security gate | Passed |
| ECS task definition | Revision 5 |
| ECS rollout state | COMPLETED |
| ALB target health | Healthy |
| Application health | HTTP 200 |
| Existing baggage retrieval | HTTP 200 |
| Original baggage history | Preserved |
| Terraform plan | No changes |

Automated deployment was successfully validated on December 19, 2026.

Terraform validation and infrastructure security scanning
are currently performed locally.

## NAT-Free Architecture and Cost Optimization

The initial architecture included a NAT Gateway to support private subnet outbound connectivity.

After implementing and validating the required VPC endpoints, the NAT Gateway was removed.

The following resources were removed:

- NAT Gateway.
- Associated Elastic IP address.
- Private subnet default route to the NAT Gateway.

A new ECS deployment was initiated after NAT Gateway removal to validate that newly launched tasks could operate without NAT connectivity.

### Validation Results

- New ECS task successfully launched.
- Container image successfully retrieved from Amazon ECR.
- ECS deployment reached a completed state.
- ALB target reported healthy.
- Application health endpoint returned HTTP 200.
- Baggage retrieval endpoint returned HTTP 200.
- Application logs successfully delivered to CloudWatch.
- Terraform plan reported no infrastructure changes.

VPC Flow Logs collected before NAT Gateway removal also demonstrated connectivity consistent with ECR API, ECR Docker, S3 image layer downloads, CloudWatch Logs, and ALB application traffic.

### Cost Optimization Measures

- Removal of unnecessary NAT Gateway infrastructure.
- Elimination of associated NAT Gateway hourly and processing charges.
- Removal of the associated Elastic IP address.
- Small Fargate CPU and memory allocation for development workloads.
- Seven-day application and network log retention.
- ECR image lifecycle management.
- Reduced container image size.
- Single-AZ interface endpoint placement for development cost control.

The architecture still incurs charges for resources including Fargate, the Application Load Balancer, interface endpoints, CloudWatch, ECR, S3, and KMS.

Actual cost savings depend on usage, regional pricing, data transfer, and endpoint charges. Billing-based savings have not yet been measured.

## Terraform Configuration

The project uses Terraform to provision and manage AWS infrastructure.

### Remote Backend Initialization

The backend infrastructure must be provisioned before initializing the main infrastructure.

Copy the backend configuration template:

    cp terraform/backend.hcl.example terraform/backend.hcl

Replace the placeholders with your own S3 bucket name and KMS key ARN.

Initialize Terraform:

    terraform -chdir=terraform init -backend-config=backend.hcl

The local backend configuration must not be committed.

### Development Variables

Create a local terraform/dev.auto.tfvars file containing:

    environment        = "dev"
    enable_nat_gateway = false
    allowed_alb_cidr   = "203.0.113.10/32"

Replace the example IP address with your trusted public IPv4 address.

The development variable file must not be committed.

### Infrastructure Validation

    terraform -chdir=terraform fmt -recursive -check
    terraform -chdir=terraform validate
    terraform -chdir=terraform plan

Review all proposed infrastructure changes before applying them.

### Infrastructure Security Scanning

    trivy config \
      --severity HIGH,CRITICAL \
      --exit-code 1 \
      --tf-vars terraform/dev.auto.tfvars \
      --skip-files "**/*.tfplan" \
      --skip-dirs "**/.terraform" \
      terraform/

## Application Verification

Retrieve the application endpoint:

    terraform -chdir=terraform output -raw application_url

Validate application health:

    curl -i "$(terraform -chdir=terraform output -raw health_check_url)"

Validate baggage retrieval:

    curl -i "$(terraform -chdir=terraform output -raw application_url)/bags/BAG-30001"

Expected HTTP response status: 200 OK.

These requests require access from the trusted IP address configured in the ALB security group.

## Engineering Results

| Engineering Metric | Result |
|---|---|
| Automated application tests | 7 passed |
| Historical v8 local API validation checks | 9 passed |
| Initial hardened container disk size | Approximately 247 MB |
| Optimized v8 container disk size | Approximately 102 MB |
| Validated v10 baseline container disk size | Approximately 153 MB |
| Historical v5-to-v8 disk size reduction | Approximately 58.7% |
| Validated v8 HIGH vulnerabilities | 0 |
| Validated v8 CRITICAL vulnerabilities | 0 |
| Automated ECS deployment | Completed |
| Validated ECS task revision | 5 |
| GitHub OIDC authentication | Verified |
| ECR security gate | Passed |
| ECR scan polling | Verified |
| Automated deployment data persistence | Verified for test record |
| ECS desired tasks | 1 |
| ECS running tasks | 1 |
| ECS pending tasks | 0 |
| ALB target health | Healthy |
| Application health endpoint | HTTP 200 |
| Baggage retrieval endpoint | HTTP 200 |
| NAT-free task deployment | Verified in both Availability Zones |
| CloudWatch log delivery | Verified |
| Post-deployment Terraform plan | No changes |

Security and deployment results reflect the environment, software versions, and vulnerability databases available at the time of validation.

## Infrastructure Security Assessment

The Terraform security assessment conducted on December 12, 2026 reported:

| Finding | Severity | Status |
|---|---|---|
| AWS-0053: Internet-facing ALB | HIGH | Documented development exception |
| AWS-0054: Unencrypted HTTP listener | CRITICAL | Documented temporary exception |

No additional HIGH or CRITICAL findings were reported.

The security scan returned exit code 1 because the two findings remain unresolved.

The bootstrap module also generated a missing-variable warning concerning state_bucket_name, limiting the completeness of its assessment.

The findings have not been suppressed.

See [Security Exceptions](docs/security-exceptions.md) for justification, compensating controls, residual risks, and remediation plans.

## Troubleshooting and Engineering Experience

This project demonstrates practical experience in:

- Terraform infrastructure provisioning and change management.
- Remote state encryption and state locking.
- Docker image optimization and vulnerability remediation.
- ECR authentication and container image publication.
- ECS task definitions and service deployment.
- ALB target group health checks.
- IAM execution and application task role separation.
- Security group troubleshooting.
- Private VPC endpoint connectivity.
- VPC Flow Logs analysis.
- NAT Gateway dependency removal.
- ECS deployment verification.
- CloudWatch application log analysis.
- Infrastructure cost optimization.
- Git version control and security-conscious documentation.

## Project Roadmap

- [x] Phase 1 — Flask API implementation
- [x] Phase 2 — Docker containerization
- [x] Phase 3 — GitHub Actions CI
- [x] Phase 4 — Container security hardening
- [x] Phase 5 — AWS networking and Terraform
- [x] Phase 6 — Amazon ECR and infrastructure security
- [x] Phase 7 — ECS Fargate, ALB, and NAT-free connectivity
- [x] Phase 8 — Amazon DynamoDB integration
- [x] Phase 9 — Automated CD pipeline using GitHub OIDC
- [ ] Phase 10 — CloudWatch monitoring and alerting
- [ ] Phase 11 — Lambda, DynamoDB Streams, and SNS
- [ ] Phase 12 — Amazon SQS integration
- [ ] Phase 13 — Amazon API Gateway
- [ ] Phase 14 — End-to-end validation and final documentation

## Current Limitations

- DynamoDB Scan is used for demonstration purposes; production access patterns require further index and query optimization.
- The application uses synthetic baggage data.
- The Flask development server must be replaced before production deployment.
- HTTPS and application authentication are pending.
- A single ECS task does not provide application-level high availability.
- NAT-free task startup has been verified in both Availability Zones, but interface endpoints remain deployed in one Availability Zone.
- ECS autoscaling is not yet configured.
- Container Insights is disabled for development cost control.
- CI/CD failure-handling branches require broader testing.
- Serialized deployments do not guarantee commit ordering.
- OIDC trust is not restricted to one specific workflow file.
- ECR image retention can limit older rollback availability.
- Terraform task configuration changes require coordinated deployment.
- Production-grade IAM trust policy restrictions and endpoint policies require further review.
- Actual infrastructure cost savings have not yet been measured.
- AWS infrastructure resources may incur ongoing charges.

## Project Status

In active development.

Amazon DynamoDB integration and persistence testing are complete.

Automated CI/CD using GitHub OIDC has been successfully
implemented and validated through ECS revision 5.

Phase 9 is complete, including automated deployment,
resilient verification and independent infrastructure validation.

The next implementation phase is CloudWatch monitoring
and alerting.

SkyTrack remains a controlled development demonstration,
not a production-ready airline baggage tracking system.

See [CI/CD Troubleshooting](docs/cicd-troubleshooting.md)
for deployment incidents and corrective actions.

This project demonstrates hands-on AWS cloud engineering,
infrastructure automation, DevOps, container orchestration,
security remediation, cost optimization, and troubleshooting.
