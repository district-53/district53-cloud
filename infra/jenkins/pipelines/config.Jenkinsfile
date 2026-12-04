pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }

    parameters {
        choice(name: 'ENV', choices: ['dev', 'stage', 'prod'], description: 'Environment to configure')
    }

    environment {
        ANSIBLE_HOST_KEY_CHECKING = 'False'
    }

    stages {
        stage('Syntax') {
            steps {
                dir('infra/ansible') {
                    ansiblePlaybook(
                        installation: 'ansible',
                        playbook: 'site.yml',
                        inventory: "inventory/${params.ENV}.aws_ec2.yml",
                        vaultCredentialsId: 'ansible-vault-pass',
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
                        vaultCredentialsId: 'ansible-vault-pass'
                    )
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
                        vaultCredentialsId: 'ansible-vault-pass'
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
