variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment (dev/staging/prod)"
  type        = string
}

variable "ecs_cluster_arn" {
  description = "ECS cluster ARN to target"
  type        = string
}

variable "ecs_service_arn" {
  description = "ECS service ARN to target"
  type        = string
}

variable "task_count_to_stop" {
  description = "Number of tasks to stop during chaos test"
  type        = number
  default     = 1
}

variable "target_tag_key" {
  description = "Tag key to filter target resources"
  type        = string
  default     = "ChaosTest"
}

variable "target_tag_value" {
  description = "Tag value to filter target resources"
  type        = string
  default     = "enabled"
}
