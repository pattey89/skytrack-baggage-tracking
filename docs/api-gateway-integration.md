# Phase 13 — API Gateway Integration

## Objective
Implement an HTTPS entry point using Amazon API Gateway HTTP API, IAM authorization and VPC Link integration with the existing Application Load Balancer.

## Implemented Components
- API Gateway HTTP API
- AWS IAM authorization
- VPC Link in two private subnets
- HTTP proxy integration with the ALB listener
- Default route and automatic stage deployment
- Request throttling: 10 requests per second, burst limit 20
- CloudWatch access logging with seven-day retention
- Dedicated security group with restricted connectivity
- Terraform create_before_destroy lifecycle management

## Incident Register

### INC-009 — API Gateway Network Failure
Status: Deferred, unresolved.

Authenticated requests to /health and /bags/BAG-40001 returned HTTP 503. CloudWatch recorded INTEGRATION_NETWORK_FAILURE with approximately nine seconds of integration latency and no backend response status.

Diagnostic checks covered VPC Link availability, integration references, ALB listener configuration, ECS target health, security groups, network ACLs and network interfaces.

Moving the VPC Link to public subnets did not resolve the issue. The original private subnet architecture was restored. The exact root cause remains unconfirmed.

### INC-010 — Systems Manager Diagnostic Report Error
Status: Identified.

The AWS Support automation runbook completed execution, but its report-generation step returned an attribute error. Its final diagnostic report could not be relied upon.

### INC-011 — Terraform Replacement Dependency
Status: Resolved.

AWS rejected deletion of a VPC Link that was still referenced by the API Gateway integration. Adding create_before_destroy to the Terraform lifecycle configuration allowed the replacement to be created before the old resource was deleted.

### INC-012 — Accidental Configuration Overwrite
Status: Resolved.

An incomplete Terraform configuration produced a plan containing five resource destructions. The plan was rejected before application. The complete configuration was restored and a corrected plan was reviewed and applied.

## Final Validation — December 23, 2026 (EST)
- VPC Link: AVAILABLE in both private subnets
- Integration references the replacement VPC Link
- Direct ALB health endpoint: HTTP 200
- Baggage retrieval: HTTP 200
- BAG-40001 status: Loaded
- Existing baggage history preserved
- Automated tests: 12 passed in 6.73 seconds
- Terraform drift: None
- Terraform detailed exit code: 0

## Security and Limitations
The API Gateway HTTPS endpoint and IAM authorization are configured, but authenticated end-to-end connectivity remains unresolved. Throttling is configured but has not been load-tested.

The existing ALB uses HTTP and restricted source-IP access. It does not provide application-level authentication. It must not be treated as a production-ready public endpoint.

Phase 14 will use the existing restricted ALB for synthetic demonstration data only. No real passenger information or confidential airline data will be used.

## Lessons Learned
- Review every Terraform plan before applying.
- Terraform validation alone does not prevent unintended resource destruction.
- Use lifecycle management to control resource replacement order.
- Resource availability does not guarantee end-to-end connectivity.
- Use CloudWatch logs to distinguish network failures from application failures.
- Timebox troubleshooting and document unresolved incidents accurately.

## Phase Status
Partially implemented — concluded with an outstanding API Gateway connectivity incident. The existing application remains operational.
