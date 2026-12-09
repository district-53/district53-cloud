List selectImages() {
    def images = ['app', 'db', 'lb'].findAll { params[it] }

    def baseCount = sh(script: "aws ec2 describe-images --owners self --filters Name=tag:Role,Values=base --query 'length(Images)' --output text", returnStdout: true).trim()
    
    if (params.base || (!images.isEmpty() && baseCount == '0')) {
        images.add(0, 'base')
    }

    if (images.isEmpty()) { error('Select at least one image') }

    return images
}

pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        timestamps()
        ansiColor('xterm')
    }

    parameters {
        booleanParam(name: 'base', defaultValue: false, description: 'Rebuild the base image (built anyway if none exists)')
        booleanParam(name: 'db', defaultValue: false, description: 'Build the db image')
        booleanParam(name: 'app', defaultValue: false, description: 'Build the app image')
        booleanParam(name: 'lb', defaultValue: false, description: 'Build the lb image')
        choice(name: 'ACTION', choices: ['validate', 'build'], description: 'validate = check templates, build = build AMIs')
    }

    stages {
        stage('Info') {
            steps {
                script {
                    def picked = ['base', 'db', 'app', 'lb'].findAll { params[it] }.join(', ') ?: 'no images'
                    currentBuild.displayName = "#${env.BUILD_NUMBER} · ${params.ACTION} · ${picked} · ${params.BRANCH}"
                }
            }
        }

        stage('Init') {
            steps {
                dir('infra/packer') {
                    sh 'packer init .'
                }
            }
        }

        stage('Ansible public key') {
            steps {
                dir('infra/packer') {
                    withCredentials([sshUserPrivateKey(credentialsId: 'ansible-ssh-key', keyFileVariable: 'SSH_KEY')]) {
                        sh 'mkdir -p keys && ssh-keygen -y -f "$SSH_KEY" > keys/ansible.pub'
                    }
                }
            }
        }

        stage('Validate') {
            steps {
                dir('infra/packer') {
                    sh "packer validate -var git_commit=${env.GIT_COMMIT} ."
                }
            }
        }

        stage('Build') {
            when { expression { params.ACTION == 'build' } }
            steps {
                dir('infra/packer') {
                    script {
                        builtImages = selectImages()
                        for (img in builtImages) {
                            sh "packer build -only='${img}.*' -var git_commit=${env.GIT_COMMIT} ."
                        }
                        currentBuild.description = "Built: ${builtImages.join(', ')}"
                    }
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
