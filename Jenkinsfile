
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

    environment {
        IMAGE_NAME = 'company/employee-cicd'
        IMAGE_TAG = "${BUILD_NUMBER}"
        CONTAINER_NAME = 'employee-cicd-app'
        HOST_PORT = '8086'
    }

    stages {

        stage('Checkout Source Code') {
            steps {
                checkout scm
                echo 'Source code checkout completed.'
            }
        }

        stage('Validate Project Structure') {
            steps {
                sh '''
                    set -eu
                    pwd
                    ls -la
                    test -d src
                    echo "Project structure is valid."
                '''
            }
        }

        stage('Verify Required Files') {
            steps {
                sh '''
                    set -eu
                    test -s src/index.html
                    test -s Dockerfile
                    test -s .dockerignore
                    test -s Jenkinsfile
                    echo "All required files are available."
                '''
            }
        }

        stage('Verify Tools') {
            steps {
                sh '''
                    git --version
                    docker version
                    curl --version
                    docker ps
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                    -t "$IMAGE_NAME:$IMAGE_TAG" .
                '''
            }
        }

        stage('Tag Docker Image') {
            steps {
                sh '''
                    docker tag \
                    "$IMAGE_NAME:$IMAGE_TAG" \
                    "$IMAGE_NAME:latest"
                '''
            }
        }

        stage('Verify Docker Image') {
            steps {
                sh '''
                    docker images "$IMAGE_NAME"

                    docker image inspect \
                    "$IMAGE_NAME:$IMAGE_TAG"

                    echo "Docker image created successfully."
                '''
            }
        }

        stage('Deploy Application') {
            steps {
                sh '''
                    set -eu

                    if docker container inspect \
                        "$CONTAINER_NAME" >/dev/null 2>&1
                    then
                        docker stop "$CONTAINER_NAME"
                        docker rm "$CONTAINER_NAME"
                    fi

                    docker run -d \
                        --name "$CONTAINER_NAME" \
                        --restart unless-stopped \
                        -p "$HOST_PORT:80" \
                        "$IMAGE_NAME:$IMAGE_TAG"

                    docker ps
                    docker port "$CONTAINER_NAME"
                '''
            }
        }

        stage('Verify Deployment Health') {
            steps {
                sh '''
                    set -eu

                    test "$(docker inspect \
                        --format='{{.State.Running}}' \
                        "$CONTAINER_NAME")" = "true"

                    curl -fsS \
                        --retry 10 \
                        --retry-delay 2 \
                        --retry-connrefused \
                        --max-time 5 \
                        "http://localhost:$HOST_PORT/" \
                        -o deployment-response.html

                    cat deployment-response.html

                    cmp src/index.html deployment-response.html

                    echo "Application health check passed."
                '''
            }
        }

        stage('Deployment Details') {
            steps {
                sh '''
                    docker ps --filter "name=$CONTAINER_NAME"
                    docker logs "$CONTAINER_NAME"

                    docker inspect \
                        --format='{{.Config.Image}}' \
                        "$CONTAINER_NAME"
                '''
            }
        }
    }

    post {
        success {
            echo 'CI/CD Pipeline completed successfully.'
            echo 'Application deployed and verified.'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'

            sh '''
                docker logs --tail 50 "$CONTAINER_NAME" || true
            '''
        }

        always {
            echo 'Pipeline execution finished.'
        }
    }
}

