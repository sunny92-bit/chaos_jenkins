# AWS FIS Chaos Testing for ECS

## Overview
Terraform configuration for AWS Fault Injection Simulator (FIS) to perform chaos testing on ECS services via Jenkins.

## Prerequisites
- AWS Account with ECS cluster and service
- Jenkins server with AWS CLI configured
- Terraform >= 1.0
- IAM permissions for FIS, ECS, and CloudWatch

## Best Practices Implemented

### Security
- Least privilege IAM role for FIS
- No hardcoded credentials
- Resource tagging for targeted chaos testing
- CloudWatch logging enabled

### Reliability
- Stop conditions configured
- Limited blast radius (COUNT selection)
- Monitoring and alerting integration
- Automated rollback capabilities

### Operations
- Infrastructure as Code (Terraform)
- CI/CD integration (Jenkins)
- Parameterized experiments
- Audit trail via CloudWatch

## Setup

1. **Configure variables:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

2. **Tag your ECS tasks:**
   Ensure your ECS task definitions include the chaos testing tag:
   ```json
   {
     "tags": [
       {
         "key": "ChaosTest",
         "value": "enabled"
       }
     ]
   }
   ```

3. **Deploy infrastructure:**
   ```bash
   terraform init
   terraform plan -var-file=terraform.tfvars
   terraform apply -var-file=terraform.tfvars
   ```

4. **Configure Jenkins:**
   - Create a new Pipeline job
   - Point to this repository
   - Configure AWS credentials in Jenkins
   - Set up webhook or schedule

## Jenkins Usage

### Deploy FIS Templates
```
ACTION: apply
ENVIRONMENT: staging
```

### Run Chaos Experiment
```
ACTION: run-chaos
ENVIRONMENT: staging
```

### Manual Execution
```bash
chmod +x run-chaos.sh
./run-chaos.sh <experiment-template-id> staging
```

## Experiment Types

### Current: ECS Task Stop
- Stops random ECS tasks
- Tests service auto-recovery
- Duration: 5 minutes
- Target: Configurable task count

### Future Enhancements
- Network latency injection
- CPU/Memory stress
- Container kill
- AZ failure simulation

## Monitoring

View experiment logs:
```bash
aws logs tail /aws/fis/my-app --follow
```

Check experiment status:
```bash
aws fis get-experiment --id <experiment-id>
```

## Safety Measures

1. **Start small**: Begin with 1 task in non-prod
2. **Monitor**: Watch CloudWatch metrics during experiments
3. **Stop conditions**: Configure alarms to auto-stop
4. **Schedule**: Run during low-traffic periods
5. **Gradual rollout**: staging → prod

## Cleanup
```bash
terraform destroy -var-file=terraform.tfvars
```

## IAM Permissions for Jenkins

Jenkins needs these AWS permissions:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "fis:StartExperiment",
        "fis:GetExperiment",
        "fis:StopExperiment",
        "fis:ListExperiments"
      ],
      "Resource": "*"
    }
  ]
}
```
