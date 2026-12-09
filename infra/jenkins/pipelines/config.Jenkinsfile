pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        timestamps()
        ansiColor('xterm')
    }

    parameters {
        choice(name: 'ENV', choices: ['dev', 'stage', 'prod'], description: 'Environment to configure')
        string(name: 'APP_BRANCH', defaultValue: 'main', description: 'Branch of district53-local (app code)')
    }

    environment {
        ANSIBLE_HOST_KEY_CHECKING = 'False'
    }

    stages {
        stage('Info') {
            steps {
                script {
                    currentBuild.displayName = "#${env.BUILD_NUMBER} · ${params.ENV} · app ${params.APP_BRANCH} · ${params.BRANCH}"
                }
            }
        }

        stage('Syntax') {
            steps {
                dir('infra/ansible') {
                    ansiblePlaybook(
                        installation: 'ansible',
                        playbook: 'site.yml',
                        inventory: "inventory/${params.ENV}.aws_ec2.yml",
                        extraVars: [d53_env: params.ENV],
                        extras: '--syntax-check'
                    )
                }
            }
        }

        stage('Show Inventory') {
            steps {
                dir('infra/ansible') {
                    sh "ansible-inventory -i inventory/${params.ENV}.aws_ec2.yml --graph"
                }
            }
        }

        stage('Ping') {
            steps {
                dir('infra/ansible') {
                    ansibleAdhoc(
                        installation: 'ansible',
                        hosts: 'all',
                        module: 'ping',
                        inventory: "inventory/${params.ENV}.aws_ec2.yml",
                        credentialsId: 'ansible-ssh-key',
                        colorized: true
                    )
                }
            }
        }

        stage('App code') {
            steps {
                dir('app-repo') {
                    git url: 'https://github.com/district-53/district53-local.git', branch: params.APP_BRANCH
                }
            }
        }

        stage('Run') {
            steps {
                dir('infra/ansible') {
                    ansiblePlaybook(
                        installation: 'ansible',
                        playbook: 'site.yml',
                        inventory: "inventory/${params.ENV}.aws_ec2.yml",
                        credentialsId: 'ansible-ssh-key',
                        colorized: true,
                        extraVars: [d53_env: params.ENV]
                    )
                }
            }
        }
    }
    post {
        cleanup {
            cleanWs()
        }
    }
}
