output "fis_experiment_template_id" {
  description = "FIS experiment template ID"
  value       = aws_fis_experiment_template.ecs_task_stop.id
}

output "fis_role_arn" {
  description = "FIS IAM role ARN"
  value       = aws_iam_role.fis_role.arn
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for FIS"
  value       = aws_cloudwatch_log_group.fis_logs.name
}
