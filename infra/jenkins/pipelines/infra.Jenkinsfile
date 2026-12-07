pipeline {
    agent any

    environment {
        CLOUDFLARE_API_TOKEN = credentials('cloudflare-api-token')
    }

    options {
        disableConcurrentBuilds()
        timeout(time: 20, unit: 'MINUTES')
    }

    parameters {
        choice(name: 'ENV', choices: ['dev', 'stage', 'prod'], description: 'Environment')
        choice(name: 'ACTION', choices: ['plan', 'apply', 'stop', 'start'], description: 'What to do')
    }

    stages {
        stage('Init') {
            when { expression { params.ACTION in ['plan', 'apply'] } }
            steps {
                dir('infra/terraform/env') {
                    sh('terraform init -input=false')
                    sh("terraform workspace select ${params.ENV}")
                }
            }
        }

        stage('Plan') {
            when { expression { params.ACTION in ['plan', 'apply'] } }
            steps {
                dir('infra/terraform/env') {
                    sh("terraform plan -input=false -var-file=workspace_vars/${params.ENV}.tfvars -out=${params.ENV}.tfplan")
                }
            }
        }

        stage('Approve') {
            when { expression { params.ACTION == 'apply' } }
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input(message: "Apply this plan to ${params.ENV}?", ok: 'Apply')
                }
            }
        }

        stage('Apply') {
            when { expression { params.ACTION == 'apply' } }
            steps {
                dir('infra/terraform/env') {
                    sh("terraform apply -input=false ${params.ENV}.tfplan")
                }
            }
        }

        stage('Stop') {
            when { expression { params.ACTION == 'stop' } }
            steps {
                sh """
                    ids=\$(aws ec2 describe-instances \
                      --filters "Name=tag:Env,Values=${params.ENV}" "Name=instance-state-name,Values=running" \
                      --query 'Reservations[].Instances[].InstanceId' --output text)
                    if [ -n "\$ids" ]; then aws ec2 stop-instances --instance-ids \$ids; else echo "Nothing to stop"; fi
                """
            }
        }

        stage('Start') {
            when { expression { params.ACTION == 'start' } }
            steps {
                sh """
                    ids=\$(aws ec2 describe-instances \
                      --filters "Name=tag:Env,Values=${params.ENV}" "Name=instance-state-name,Values=stopped" \
                      --query 'Reservations[].Instances[].InstanceId' --output text)
                    if [ -n "\$ids" ]; then aws ec2 start-instances --instance-ids \$ids; else echo "Nothing to start"; fi
                """
            }
        }
    }

    post {
        cleanup {
            cleanWs()
        }
    }
}
