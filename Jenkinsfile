pipeline {
    agent any

    parameters {
        choice(name: 'ACTION', choices: ['plan', 'apply', 'destroy', 'run-chaos'], description: 'Terraform action')
        string(name: 'ENVIRONMENT', defaultValue: 'staging', description: 'Environment')
    }

    environment {
        AWS_DEFAULT_REGION = 'us-east-1'
        TF_IN_AUTOMATION = 'true'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            when {
                expression { params.ACTION in ['plan', 'apply', 'destroy'] }
            }
            steps {
                dir('v1') {
                    sh 'terraform init'
                }
            }
        }

        stage('Terraform Plan') {
            when {
                expression { params.ACTION == 'plan' }
            }
            steps {
                dir('v1') {
                    sh 'terraform plan -var-file=terraform.tfvars -out=tfplan'
                }
            }
        }

        stage('Terraform Apply') {
            when {
                expression { params.ACTION == 'apply' }
            }
            steps {
                dir('v1') {
                    sh 'terraform apply -var-file=terraform.tfvars -auto-approve'
                }
            }
        }

        stage('Run Chaos Experiment') {
            when {
                expression { params.ACTION == 'run-chaos' }
            }
            steps {
                script {
                    dir('v1') {
                        def templateId = sh(
                            script: 'terraform output -raw fis_experiment_template_id',
                            returnStdout: true
                        ).trim()

                        echo "Starting FIS experiment: ${templateId}"

                        def experimentId = sh(
                            script: """
                                aws fis start-experiment \
                                    --experiment-template-id ${templateId} \
                                    --query 'experiment.id' \
                                    --output text
                            """,
                            returnStdout: true
                        ).trim()

                        echo "Experiment started: ${experimentId}"

                        // Monitor experiment
                        timeout(time: 10, unit: 'MINUTES') {
                            waitUntil {
                                def status = sh(
                                    script: """
                                        aws fis get-experiment \
                                            --id ${experimentId} \
                                            --query 'experiment.state.status' \
                                            --output text
                                    """,
                                    returnStdout: true
                                ).trim()

                                echo "Experiment status: ${status}"
                                return status in ['completed', 'failed', 'stopped']
                            }
                        }
                    }
                }
            }
        }

        stage('Terraform Destroy') {
            when {
                expression { params.ACTION == 'destroy' }
            }
            steps {
                input message: 'Confirm destroy?', ok: 'Destroy'
                dir('v1') {
                    sh 'terraform destroy -var-file=terraform.tfvars -auto-approve'
                }
            }
        }
    }

    post {
        always {
            cleanWs()
        }
        success {
            echo 'Pipeline completed successfully'
        }
        failure {
            echo 'Pipeline failed'
        }
    }
}
