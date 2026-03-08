terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# IAM Role for FIS
resource "aws_iam_role" "fis_role" {
  name = "${var.project_name}-fis-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "fis.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "fis_policy" {
  name = "${var.project_name}-fis-policy"
  role = aws_iam_role.fis_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:ListTasks",
          "ecs:DescribeTasks",
          "ecs:StopTask",
          "ecs:DescribeContainerInstances",
          "ecs:ListContainerInstances"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
      }
    ]
  })
}

# FIS Experiment Template - Stop ECS Tasks
resource "aws_fis_experiment_template" "ecs_task_stop" {
  description = "Stop random ECS tasks to test resilience"
  role_arn    = aws_iam_role.fis_role.arn

  stop_condition {
    source = "none"
  }

  action {
    name      = "StopECSTasks"
    action_id = "aws:ecs:stop-task"

    parameter {
      key   = "duration"
      value = "PT5M"
    }

    target {
      key   = "Tasks"
      value = "ecs-tasks-target"
    }
  }

  target {
    name           = "ecs-tasks-target"
    resource_type  = "aws:ecs:task"
    selection_mode = "COUNT(${var.task_count_to_stop})"

    resource_tag {
      key   = var.target_tag_key
      value = var.target_tag_value
    }

    filter {
      path   = "Cluster"
      values = [var.ecs_cluster_arn]
    }

    filter {
      path   = "Service"
      values = [var.ecs_service_arn]
    }
  }

  tags = {
    Name        = "${var.project_name}-ecs-chaos"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# CloudWatch Log Group for FIS logs
resource "aws_cloudwatch_log_group" "fis_logs" {
  name              = "/aws/fis/${var.project_name}"
  retention_in_days = 7
}
