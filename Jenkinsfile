pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    parameters {
        string(
            name: 'EC2_HOST',
            defaultValue: '',
            description: 'Public IP or DNS name of the application EC2 host',
            trim: true
        )
    }

    environment {
        IMAGE_NAME = 'benjaminssempala/project6-app'
        TAG        = "${env.BUILD_NUMBER}"
        SSH_OPTS   = '-o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=10'
        CONTAINER  = 'project6-app'
    }

    stages {
        stage('Validate deployment') {
            steps {
                script {
                    if (!params.EC2_HOST?.trim()) {
                        error('EC2_HOST is required for deployment')
                    }
                }
            }
        }

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test'){
            steps {
                sh 'echo "Running tests..."'
                sh 'docker build --no-cache --target test app'
            }
        }

        stage('Build image') {
            steps {
                sh 'docker build -t "$IMAGE_NAME:$TAG" -t "$IMAGE_NAME:latest" app'
            }
            }
        
        stage('Scan Image'){
            steps {
                sh '''
            docker run --rm \
              -v /var/run/docker.sock:/var/run/docker.sock \
              -v trivy-cache:/root/.cache \
              aquasec/trivy:0.76.1 image \
              --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 \
              "$IMAGE_NAME:$TAG"
        '''
            }
        }

        stage('Push Image') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'registry_creds', usernameVariable: 'REG_USER', passwordVariable: 'REG_PASS')]) {
                    sh '''
                        set +x
                        echo "$REG_PASS" | docker login -u "$REG_USER" --password-stdin
                        docker push "$IMAGE_NAME:$TAG"
                        docker push "$IMAGE_NAME:latest"
                    '''
                }
            }
        }

        stage('Deploy to EC2') {
            steps {
                sshagent(credentials: ['ec2_ssh']) {
                    sh '''
                        set -eu
                        remote="ec2-user@$EC2_HOST"

                        # 1. Get the image this build just pushed
                        ssh $SSH_OPTS "$remote" "sudo docker pull $IMAGE_NAME:$TAG"

                        # 2. Remove the previous container, if there is one
                        ssh $SSH_OPTS "$remote" "sudo docker rm -f $CONTAINER 2>/dev/null || true"

                        # 3. Start the new container
                        ssh $SSH_OPTS "$remote" "sudo docker run -d \
                            --name $CONTAINER \
                            --restart unless-stopped \
                            -p 3000:3000 \
                            -e APP_VERSION=$TAG \
                            --log-driver awslogs \
                            --log-opt awslogs-region=eu-west-1 \
                            --log-opt awslogs-group=/project6/app \
                            $IMAGE_NAME:$TAG"
                    '''
                }
            }
        }

        stage('Health check') {
            steps {
                sshagent(credentials: ['ec2_ssh']) {
                    sh '''
                        set -eu
                        remote="ec2-user@$EC2_HOST"

                        for attempt in $(seq 1 12); do
                            if ssh $SSH_OPTS "$remote" "curl -fsS --max-time 3 http://127.0.0.1:3000/health"; then
                                echo "Health check passed on attempt $attempt"
                                exit 0
                            fi
                            echo "Not healthy yet (attempt $attempt/12), retrying in 5s"
                            sleep 5
                        done

                        echo "App did not become healthy. Last container logs:"
                        ssh $SSH_OPTS "$remote" "sudo docker logs --tail 50 $CONTAINER" || true
                        exit 1
                    '''
                }
            }
        }


    }
}
