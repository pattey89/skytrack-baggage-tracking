
# SkyTrack — SQS Failure Handling

## 1. Objective

Implement a reliable failure-handling mechanism for
DynamoDB Streams and Lambda using Amazon SQS.

## 2. Architecture

DynamoDB → DynamoDB Streams → Lambda → SNS

Failure path:

Lambda → Automatic Retries → SQS Failure Destination

## 3. Infrastructure Configuration

- Queue: skytrack-dev-baggage-failures
- Queue type: Standard
- Region: us-east-1
- Server-side encryption: SQS managed
- Message retention: 14 days
- Visibility timeout: 60 seconds
- Long polling: 20 seconds
- Maximum Lambda retries: 3
- Maximum record age: 3600 seconds
- Partial batch failure reporting: Enabled

## 4. Security

The Lambda execution role was updated with the
sqs:SendMessage permission restricted to the
designated SQS queue ARN.

Existing DynamoDB, SNS, KMS and CloudWatch
permissions were preserved.

All infrastructure is managed through Terraform.

## 5. Deployment Results

- Resources added: 1
- Resources changed: 2
- Resources destroyed: 0
- Lambda event source mapping: Enabled

## 6. End-to-End Failure Testing

Test date: December 23, 2026 (UTC)

A synthetic baggage record was inserted into
DynamoDB without the required status attribute.

Test record: BAG-SQS-FAIL-001

Observed results:

- Lambda detected missing required attributes.
- Initial processing attempt failed.
- Three automatic retries occurred.
- Total invocation count: 4.
- Failure condition: RetryAttemptsExhausted.
- Failed batch metadata reached Amazon SQS.
- Stream sequence numbers matched.
- Failed batch size: 1.
- Observed retry duration: approximately 1.44 seconds.
- Peak Lambda memory usage: 86 MB of 128 MB.

The malformed record was removed after testing.

## 7. Troubleshooting

### INC-007: Missing Terraform Event Source Update

The initial Terraform plan did not include the
Lambda event source mapping update.

Resolution:
Saved the destination configuration and regenerated
the Terraform plan.

The corrected plan contained one resource addition
and two in-place updates.

### INC-008: Git Bash Path Conversion

CloudWatch Logs retrieval failed with an
InvalidParameterException.

Resolution:
Used MSYS_NO_PATHCONV=1 to prevent automatic
Windows path conversion.

CloudWatch Logs retrieval then succeeded.

## 8. Final Validation

- Application health: Healthy
- Existing baggage records: Preserved
- Baggage status history: Preserved
- Automated tests: 12 passed
- Latest test duration: 5.09 seconds
- Terraform drift: None

## 9. Known Limitations

- SQS stores failed stream batch metadata rather
  than the complete original baggage event.
- DynamoDB Streams retain records for 24 hours.
- Automated event replay is not implemented.
- Dedicated SQS CloudWatch alarms are deferred.
- Duplicate event processing remains possible.
- Synthetic failure evidence is temporarily retained
  in the queue.
- Failure testing covered a single malformed record,
  not every possible failure scenario.

## 10. Conclusion

SkyTrack successfully demonstrated automatic
event retries, partial batch failure reporting,
and delivery of failed batch metadata to SQS
without losing existing baggage data.
