
# Phase 11 — Event-Driven Architecture

## Objective

Implement asynchronous baggage notifications and automated
infrastructure monitoring alerts using AWS managed services.

## Architecture

Baggage notification workflow:

ECS Fargate → DynamoDB → DynamoDB Streams → Lambda → SNS → Email

Operational monitoring workflow:

ECS / ALB / DynamoDB → CloudWatch Alarms → SNS → Email

## Implemented Components

- Two dedicated Amazon SNS topics.
- Confirmed email subscriptions.
- AWS-managed KMS encryption for baggage notifications.
- DynamoDB Streams with NEW_AND_OLD_IMAGES.
- Python 3.12 Lambda baggage processor.
- Least-privilege Lambda IAM permissions.
- Terraform-managed Lambda deployment package.
- DynamoDB event source mapping.
- Partial batch failure reporting.
- Maximum retry attempts and record age configuration.
- Seven-day Lambda log retention.
- Eleven CloudWatch alarms integrated with SNS.
- ALARM and OK recovery notifications.
- Restricted SNS topic policy using SourceAccount and SourceArn.

## Validation Results

- 12 unit tests passed in 7.58 seconds.
- Terraform formatting and validation passed.
- Terraform plan reported no changes.
- Live application health check passed.
- Baggage registration and status update notifications verified.
- Simulated CloudWatch alarm and recovery emails confirmed.
- All 11 alarms configured with 22 notification actions.
- Existing baggage records and status history preserved.

## Troubleshooting

### INC-005 — SNS SMS Origination Identity

Problem:
SMS sandbox verification failed because no eligible origination
identity was available.

Resolution:
Disabled optional SMS notifications and retained email delivery.

### INC-006 — Terraform Resource Declaration Error

Problem:
SNS policy code accidentally replaced cloudwatch.tf, resulting
in undeclared CloudWatch alarm resource references.

Resolution:
Moved the SNS policy into sns_policy.tf, restored cloudwatch.tf
from Git, and applied notification settings to all eight resource
blocks managing eleven alarms.

Result:
Terraform validation and deployment completed successfully.

## Known Limitations

- Operational SNS topic encryption is deferred.
- SMS delivery is disabled.
- Duplicate event notifications are possible.
- Lambda failure destination is planned for Phase 12.
- Actual DynamoDB throttling was not induced.
- Alarm notification delivery was tested through simulated states.
- Comprehensive retry and failure testing remains pending.
- Alarm history output was not independently reviewed.

## Status

Phase 11 implementation and integration validation completed.
