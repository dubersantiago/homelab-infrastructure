pipeline {
    agent any

    options {
        ansiColor('xterm')
    }

    environment {
        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
        TF_WORKING_DIR = 'terraform/proxmox'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                dir("${TF_WORKING_DIR}") {
                    sh 'terraform init -input=false'
                }
            }
        }

        stage('Terraform Format') {
            steps {
                dir("${TF_WORKING_DIR}") {
                    sh 'terraform fmt -check -recursive'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir("${TF_WORKING_DIR}") {
                    sh 'terraform validate'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                dir("${TF_WORKING_DIR}") {
                    withCredentials([
                        file(credentialsId: 'vars terraform', variable: 'TFVARS_FILE')
                    ]) {
                        sh '''
                            cp "$TFVARS_FILE" terraform.tfvars
                            terraform plan -input=false -no-color
                            rm -f terraform.tfvars
                        '''
                    }
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline finalizado correctamente.'
        }

        failure {
            echo 'El pipeline falló. Revisa el stage que presentó el error.'
        }
    }
}