# SkyTrack — Security Exceptions

## 1. Overview

This document records known security findings associated with the SkyTrack development environment.

- Project: SkyTrack Baggage Tracking System
- Environment: Development
- Infrastructure: AWS ECS Fargate
- Infrastructure as Code: Terraform
- Security Scanner: Trivy v0.76.2
- Assessment Date: December 12, 2026
- Status: Development exceptions only

## 2. AWS-0053 — Internet-Facing Application Load Balancer

**Severity:** HIGH

**Affected resource:** aws_lb.skytrack

### Justification

The Application Load Balancer provides an external entry point for controlled application testing and demonstration.

### Compensating Controls

- Inbound HTTP access restricted to a trusted IPv4 /32 CIDR.
- ECS tasks deployed in private subnets.
- Public IP assignment disabled for ECS tasks.
- ECS inbound application traffic restricted to the ALB security group.
- Restricted outbound security group rules.
- VPC Flow Logs enabled.

### Residual Risk

The load balancer remains internet-facing. IP-based restrictions do not replace application authentication or other application-layer security controls.

### Remediation Plan

- Introduce application authentication and authorization.
- Review AWS WAF requirements.
- Reassess public exposure before production deployment.

## 3. AWS-0054 — Unencrypted HTTP Listener

**Severity:** CRITICAL

**Affected resource:** aws_lb_listener.http

### Justification

HTTP is temporarily used for controlled development testing because a custom domain and TLS certificate have not yet been configured.

### Compensating Controls

- Access restricted to a trusted development IP address.
- Only synthetic baggage tracking data used.
- No sensitive customer information or credentials transmitted.
- ECS containers remain within private subnets.

### Residual Risk

HTTP traffic is unencrypted and remains susceptible to interception and modification. IP restrictions do not provide encryption.

### Remediation Plan

- Configure a custom domain.
- Provision an AWS Certificate Manager certificate.
- Configure an HTTPS listener on port 443.
- Redirect HTTP requests to HTTPS.
- Repeat security and connectivity assessments.

## 4. Security Assessment Results

| Metric | Result |
|---|---|
| Reported configuration targets | 8 |
| HIGH findings | 1 |
| CRITICAL findings | 1 |
| Additional HIGH or CRITICAL findings | None reported |
| Trivy exit code | 1 |
| Findings suppressed | None |

The bootstrap module generated a warning concerning the missing state_bucket_name variable. A separate assessment with the required variable supplied is necessary for complete bootstrap evaluation.

## 5. Exception Review

These exceptions apply only to the controlled development environment.

They must be reviewed before expanding application access, introducing sensitive information or deploying to production.

The current implementation must not be represented as production-ready or as having passed all security checks.