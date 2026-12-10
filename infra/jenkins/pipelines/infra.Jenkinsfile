pipeline {
    agent any

    environment {
        CLOUDFLARE_API_TOKEN = credentials('cloudflare-api-token')
    }

    options {
        disableConcurrentBuilds()
        timeout(time: 20, unit: 'MINUTES')
        timestamps()
        ansiColor('xterm')
    }

    parameters {
        choice(name: 'ENV', choices: ['dev', 'stage', 'prod'], description: 'Environment')
        choice(name: 'ACTION', choices: ['plan', 'apply', 'stop', 'start'],
               description: 'plan = show changes, apply = plan + approve + apply, stop / start = servers of the environment')
    }

    stages {
        stage('Info') {
            steps {
                script {
                    currentBuild.displayName = "#${env.BUILD_NUMBER} · ${params.ENV} · ${params.ACTION} · ${params.BRANCH}"
                }
            }
        }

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
                    script {
                        currentBuild.description = sh(
                            script: "terraform show -no-color ${params.ENV}.tfplan | grep -E '^(Plan:|No changes)' || true",
                            returnStdout: true
                        ).trim()
                    }
                }
            }
        }

        stage('Scan plan') {
            when { expression { params.ACTION in ['plan', 'apply'] } }
            steps {
                dir('infra/terraform/env') {
                    sh "terraform show -json ${params.ENV}.tfplan > tfplan.json"
                    sh 'trivy config --severity HIGH,CRITICAL --ignorefile ../.trivyignore --exit-code 1 tfplan.json'
                }
            }
        }

        stage('Approve') {
            when { expression { params.ACTION == 'apply' } }
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input(message: "Apply to ${params.ENV}? ${currentBuild.description}", ok: 'Apply')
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
