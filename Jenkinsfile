def withAwsCreds(Closure body) {
    withCredentials([
        aws(
            credentialsId: env.AWS_CREDENTIALS_ID,
            accessKeyVariable: 'AWS_ACCESS_KEY_ID',
            secretKeyVariable: 'AWS_SECRET_ACCESS_KEY'
        )
    ]) {
        withEnv(["AWS_DEFAULT_REGION=${env.TF_VAR_region}"]) {
            body()
        }
    }
}

pipeline {
    agent {
        label 'docker-agent'
    }

    parameters {
        choice(name: 'ENV', choices: ['dev', 'prod'])
    }

    options {
        timeout(time: 10, unit: 'MINUTES')
    }

    environment {
        FLOCI_ENDPOINT      = "${params.ENV == 'dev' ? 'http://floci:4566' : ''}"
        AWS_CREDENTIALS_ID  = "${params.ENV == 'prod' ? 'aws-prod' : 'aws-floci'}"

        TF_VAR_region       = "us-east-1"
        TF_VAR_prefix       = "aws-orderly-000"
    }

    stages {
        stage('Pre pipeline') {
            parallel {
                stage("Verify floci is running") {
                    when { expression { params.ENV == 'dev' } }
                    steps {
                        sh 'curl -so /dev/null -w "%{http_code}" $FLOCI_ENDPOINT'
                    }
                }

                stage("Terraform plan") {
                    steps {
                        dir("infra") {
                            sh '''
                            terraform fmt -check -recursive
                            terraform init
                            terraform validate
                            '''
                        }
                    }
                }

                stage('Install dependencies') {
                    steps {
                        dir('project') {
                            sh 'uv sync --frozen'
                        }
                    }
                }
            }
        }

        stage("Initialize ECR") {
            steps {
                dir("infra") {
                    withAwsCreds {
                        sh '''
                            terraform init -input=false
                            terraform apply -auto-approve -input=false -var aws_endpoint="$FLOCI_ENDPOINT" \
                                -target=aws_ecr_repository.img_repo
                        '''
                        script {
                            env.ECR_REPO = "${env.TF_VAR_prefix}-img-repo"
                            env.ECR_URL = sh(script: 'aws ecr describe-repositories ${FLOCI_ENDPOINT:+--endpoint-url "$FLOCI_ENDPOINT"} --repository-names "$TF_VAR_prefix-img-repo" --query "repositories[0].repositoryUri" --output text', returnStdout: true).trim()

                            if (params.ENV == 'dev') {
                                env.GROUP_ID = sh(script: 'aws sts get-caller-identity ${FLOCI_ENDPOINT:+--endpoint-url "$FLOCI_ENDPOINT"} --query Account --output text', returnStdout: true).trim()
                                env.ECR_URL = "localhost:4566/${env.GROUP_ID}/${env.TF_VAR_region}/${env.ECR_REPO}"
                            }
                        }
                    }
                }
            }
        }

        stage("Build image") {
            steps {
                script {
                    env.IMAGE_TAG = "build-${env.BUILD_NUMBER}"
                }
                dir("project") {
                    sh 'docker build -t "$ECR_URL:core-$IMAGE_TAG" lambdas/core'
                    sh 'docker build -t "$ECR_URL:order-processor-$IMAGE_TAG" lambdas/order_processor'
                }
            }
        }

        stage("Scan image") {
            steps {
                sh '''
                    for IMG in core order-processor; do
                        docker run --rm \
                            -v /var/run/docker.sock:/var/run/docker.sock \
                            -v trivy-cache:/root/.cache/ \
                            aquasec/trivy image \
                                --scanners vuln \
                                --severity CRITICAL \
                                --ignore-unfixed \
                                --exit-code 1 \
                                "$ECR_URL:$IMG-$IMAGE_TAG"
                    done
                '''
            }
        }

        stage("Push image to ECR") {
            steps {
                withAwsCreds {
                    sh '''
                        aws ecr get-login-password ${FLOCI_ENDPOINT:+--endpoint-url "$FLOCI_ENDPOINT"} | docker login --username AWS --password-stdin "${ECR_URL%%/*}"

                        docker push "$ECR_URL:core-$IMAGE_TAG"
                        docker push "$ECR_URL:order-processor-$IMAGE_TAG"
                    '''
                }
            }
        }

        stage('Deploy infrastructure') {
            steps {
                withAwsCreds {
                    dir('infra') {
                        sh 'terraform apply -auto-approve -input=false -var aws_endpoint="$FLOCI_ENDPOINT" -var image_tag=$IMAGE_TAG'
                        script {
                            env.APIGATEWAY_URL = sh(script: 'terraform output -raw apigateway_url', returnStdout: true).trim()
                            env.API_ID = env.APIGATEWAY_URL.replaceFirst('^https://', '').tokenize('.')[0]

                            env.WEBSITE_BUCKET  = sh(script: 'terraform output -raw website_url', returnStdout: true).trim().replaceFirst('^https?://', '').tokenize('.')[0]
                            
                            env.API_BROWSER_URL = params.ENV == 'dev' ? "http://localhost:4566/restapis/${env.API_ID}/dev/_user_request_" : env.APIGATEWAY_URL
                            env.API_TEST_URL    = params.ENV == 'dev' ? "http://floci:4566/restapis/${env.API_ID}/dev/_user_request_" : env.APIGATEWAY_URL
                        }
                    }
                }
            }
        }

        stage("Add seed data") {
            when { expression { params.ENV == 'dev' } }
            steps {
                withAwsCreds {
                    dir("project/script") {
                        sh 'uv run --frozen python seed_data.py'
                    }
                }
            }
        }

        stage("API testing") {
            steps {
                dir('project/script') {
                    sh 'BASE_URL="$API_TEST_URL" uv run --frozen pytest -v test_api.py'
                }
            }
        }

        stage("Deploy frontend") {
            steps {
                withAwsCreds {
                    sh '''
                        sed -i "s|const API_URL = \\"\\";|const API_URL = \\"$API_BROWSER_URL\\";|" frontend/script/*.js

                        aws s3 sync frontend/ s3://$WEBSITE_BUCKET ${FLOCI_ENDPOINT:+--endpoint-url "$FLOCI_ENDPOINT"} \
                            --delete
                    '''
                }
            }
        }
    }

    post {
        always {
            sh '''
                docker rmi "$ECR_URL:core-$IMAGE_TAG" || true
                docker rmi "$ECR_URL:order-processor-$IMAGE_TAG" || true
                docker logout "${ECR_URL%%/*}" || true
            '''
        }
    }
}
