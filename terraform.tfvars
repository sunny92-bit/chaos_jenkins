aws_region         = "us-east-1"
project_name       = "my-app"
environment        = "staging"
ecs_cluster_arn    = "arn:aws:ecs:us-east-1:123456789012:cluster/my-cluster"
ecs_service_arn    = "arn:aws:ecs:us-east-1:123456789012:service/my-cluster/my-service"
task_count_to_stop = 1
target_tag_key     = "ChaosTest"
target_tag_value   = "enabled"
