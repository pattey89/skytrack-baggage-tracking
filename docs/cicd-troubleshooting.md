# SkyTrack CI/CD Troubleshooting

Date: December 19, 2026
Environment: AWS Development

## INC-001: GitHub OIDC Authentication Failure

### Symptoms

GitHub Actions failed to authenticate to AWS.

Error:
Not authorized to perform sts:AssumeRoleWithWebIdentity

### Root Cause

The IAM trust policy expected a traditional GitHub
repository subject claim, while the actual OIDC subject
included immutable owner and repository identifiers.

### Investigation

- Verified the AWS OIDC provider.
- Reviewed the IAM trust policy.
- Verified the STS audience.
- Temporarily inspected selected OIDC token claims.
- Compared the actual and expected subject claims.

### Resolution

Updated the Terraform-managed IAM trust policy to match
the actual immutable repository subject.

Preserved repository, main-branch and audience restrictions.

### Validation

- Terraform plan reviewed and applied.
- OIDC authentication succeeded.
- AWS identity verification succeeded.
- ECR authentication succeeded.

### Lesson Learned

IAM trust policies must match actual OIDC token claims.
Avoid weakening trust restrictions to resolve authentication
failures.

## INC-002: Incorrect ECR Image Scan Target

### Symptoms

Image publication succeeded, but ECR vulnerability scan
retrieval failed with ScanNotFoundException.

### Root Cause

The published image used an OCI image index containing
an application manifest and a build attestation.

The workflow attempted to retrieve scan findings using
the parent image tag instead of the application digest.

### Investigation

- Verified ECR scan-on-push configuration.
- Inspected the published image using Docker Buildx.
- Identified the Linux/AMD64 child manifest.
- Retrieved vulnerability findings using the child digest.

### Resolution

Implemented dynamic image manifest detection and
Linux/AMD64 child digest resolution.

### Validation

The application image returned completed ECR scan results
with zero reported HIGH or CRITICAL findings.

### Lesson Learned

Container image tags can reference image indexes rather
than individual application manifests.

## INC-003: Asynchronous ECR Scan Initialization

### Symptoms

ECR scan retrieval failed immediately after image publication,
even when the correct application digest was selected.

### Root Cause

The vulnerability scan results were not yet available.

A subsequent request for the same digest returned a
completed scan, supporting the scan timing diagnosis.

### Resolution

Implemented bounded polling:

- Maximum attempts: 30.
- Retry interval: 10 seconds.
- Retry ScanNotFoundException.
- Retry PENDING and IN_PROGRESS.
- Reject unexpected errors and statuses.
- Block HIGH and CRITICAL findings.
- Block deployment if scan verification fails.

### Validation

The corrected CI/CD pipeline completed successfully.

Successful commit: 389ffb9
ECS task definition: skytrack-dev:3

Independent verification confirmed:

- ECS service ACTIVE.
- Desired tasks: 1.
- Running tasks: 1.
- Pending tasks: 0.
- Rollout state: COMPLETED.
- ALB target healthy.
- Application health HTTP 200.
- Existing baggage retrieval HTTP 200.
- Original baggage history preserved.
- Terraform plan exit code 0.

### Lesson Learned

Asynchronous cloud operations require bounded retries
and explicit completion verification.

Retry mechanisms must not bypass security gates.

## Remaining Engineering Considerations

- Broader testing of failure-handling branches.
- Protection against stale commit deployments.
- Review of third-party GitHub Actions version pinning.
- Coordination of Terraform task configuration changes.
- ECR image retention and rollback availability.
- Final verification after temporary diagnostic removal.

## Conclusion

These incidents demonstrate practical troubleshooting
across cloud identity, container manifests, asynchronous
AWS operations, security scanning and automated deployment.

SkyTrack remains a development demonstration rather
than a production-ready application.
