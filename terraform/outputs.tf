
output "application_url" {
  description = "Public URL for the SkyTrack application"
  value       = "http://${aws_lb.skytrack.dns_name}"
}

output "health_check_url" {
  description = "SkyTrack application health endpoint"
  value       = "http://${aws_lb.skytrack.dns_name}/health"
}

output "ecs_cluster_name" {
  description = "SkyTrack ECS cluster name"
  value       = aws_ecs_cluster.skytrack.name
}

output "ecs_service_name" {
  description = "SkyTrack ECS service name"
  value       = aws_ecs_service.skytrack.name
}

output "ecs_task_definition_arn" {
  description = "SkyTrack ECS task definition ARN"
  value       = aws_ecs_task_definition.skytrack.arn
}

output "ecr_repository_url" {
  description = "SkyTrack ECR repository URL"
  value       = aws_ecr_repository.skytrack.repository_url
}

output "cloudwatch_log_group" {
  description = "SkyTrack application log group"
  value       = aws_cloudwatch_log_group.ecs.name
}

output "alb_target_group_arn" {
  description = "SkyTrack ALB target group ARN"
  value       = aws_lb_target_group.skytrack.arn
}
