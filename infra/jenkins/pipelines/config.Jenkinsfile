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
        gitParameter(name: 'APP_BRANCH', description: 'Branch of district53-local (app code)',
                     type: 'PT_BRANCH', defaultValue: 'main', branchFilter: 'origin/(.*)',
                     useRepository: '.*district53-local.*', sortMode: 'ASCENDING_SMART',
                     selectedValue: 'DEFAULT', quickFilterEnabled: true)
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
                        inventory: "inventories/${params.ENV}",
                        extraVars: [d53_env: params.ENV],
                        extras: '--syntax-check'
                    )
                }
            }
        }

        stage('Show Inventory') {
            steps {
                dir('infra/ansible') {
                    sh "ansible-inventory -i inventories/${params.ENV} --graph"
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
                        inventory: "inventories/${params.ENV}",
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

        stage('Tests') {
            steps {
                dir('app-repo/app') {
                    sh '''
                        python3 -m venv "$WORKSPACE/test-venv"
                        "$WORKSPACE/test-venv/bin/pip" install -q -r requirements.txt -r requirements-dev.txt
                        "$WORKSPACE/test-venv/bin/python" -m pytest tests -q -p no:cacheprovider
                    '''
                }
            }
        }

        stage('Run') {
            steps {
                dir('infra/ansible') {
                    ansiblePlaybook(
                        installation: 'ansible',
                        playbook: 'site.yml',
                        inventory: "inventories/${params.ENV}",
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
