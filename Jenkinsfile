pipeline {
    agent any

    options {
        ansiColor('xterm')
    }

    environment {
        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                dir('terraform/proxmox') {
                    sh 'terraform init -input=false -no-color'
                }
            }
        }

        stage('Terraform Format') {
            steps {
                dir('terraform/proxmox') {
                    sh 'terraform fmt -check -recursive -no-color'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir('terraform/proxmox') {
                    sh 'terraform validate -no-color'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                dir('terraform/proxmox') {
                    withCredentials([
                        file(
                            credentialsId: 'vars terraform',
                            variable: 'TFVARS_FILE'
                        )
                    ]) {
                        sh '''
                            cp "$TFVARS_FILE" terraform.tfvars
                            trap 'rm -f terraform.tfvars' EXIT

                            terraform plan \
                                -input=false \
                                -no-color \
                                -out=tfplan

                            terraform show \
                                -no-color \
                                tfplan > tfplan.txt
                        '''
                    }
                }
            }
        }

        stage('Safety Check') {
            steps {
                sh '''
                    # TEMPORAL: no aborta, para retirar pve03. Restaurar el exit 1 tras el apply.
                    if grep -E "will be destroyed|must be replaced" terraform/proxmox/tfplan.txt; then
                        echo "AVISO: el plan destruye o reemplaza recursos (Safety Check desactivado temporalmente)."
                    fi
                '''
            }
        }

        stage('Archive Terraform Plan') {
            steps {
                archiveArtifacts(
                    artifacts: 'terraform/proxmox/tfplan,terraform/proxmox/tfplan.txt',
                    fingerprint: true
                )
            }
        }

        stage('Approval') {
            steps {
                input(
                    message: '¿Aplicar estos cambios de Terraform en Proxmox?',
                    ok: 'Aplicar'
                )
            }
        }

        stage('Terraform Apply') {
            steps {
                dir('terraform/proxmox') {
                    withCredentials([
                        file(
                            credentialsId: 'vars terraform',
                            variable: 'TFVARS_FILE'
                        )
                    ]) {
                        sh '''
                            cp "$TFVARS_FILE" terraform.tfvars
                            trap 'rm -f terraform.tfvars' EXIT

                            terraform apply \
                                -input=false \
                                -no-color \
                                tfplan
                        '''
                    }
                }
            }
        }

        stage('Ansible') {
            steps {
                dir('ansible') {
                    withCredentials([
                        sshUserPrivateKey(
                            credentialsId: 'homelab-ssh',
                            keyFileVariable: 'SSH_KEY'
                        )
                    ]) {
                        sh '''
                            ansible-galaxy collection install -r requirements.yml

                            ansible-playbook playbooks/site.yml \
                                --private-key "$SSH_KEY"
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
            echo 'El pipeline falló. Revisa el stage correspondiente.'
        }
    }
}