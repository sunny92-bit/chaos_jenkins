#!/bin/bash
set -e

EXPERIMENT_TEMPLATE_ID=$1
ENVIRONMENT=${2:-staging}

if [ -z "$EXPERIMENT_TEMPLATE_ID" ]; then
    echo "Usage: $0 <experiment-template-id> [environment]"
    exit 1
fi

echo "Starting chaos experiment: $EXPERIMENT_TEMPLATE_ID"

EXPERIMENT_ID=$(aws fis start-experiment \
    --experiment-template-id "$EXPERIMENT_TEMPLATE_ID" \
    --tags "Environment=$ENVIRONMENT,Automation=Jenkins" \
    --query 'experiment.id' \
    --output text)

echo "Experiment started: $EXPERIMENT_ID"

# Monitor experiment
while true; do
    STATUS=$(aws fis get-experiment \
        --id "$EXPERIMENT_ID" \
        --query 'experiment.state.status' \
        --output text)

    echo "Status: $STATUS"

    if [[ "$STATUS" == "completed" ]]; then
        echo "Experiment completed successfully"
        exit 0
    elif [[ "$STATUS" == "failed" ]] || [[ "$STATUS" == "stopped" ]]; then
        echo "Experiment $STATUS"
        exit 1
    fi

    sleep 10
done
