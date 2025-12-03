pipeline {
    agent any
    
    environment {
        DOCKER_REGISTRY = credentials('docker-registry-credentials')
        DOCKER_IMAGE_HTTPD = 'my-apache2:latest'
        DOCKER_IMAGE_MARIADB = 'my-mariadb:latest'
        REGISTRY_URL = 'docker.io'
    }
    
    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timestamps()
        timeout(time: 1, unit: 'HOURS')
    }
    
    stages {
        stage('Checkout') {
            steps {
                script {
                    echo "Checking out code from repository..."
                    checkout scm
                }
            }
        }
        
        stage('Build HTTPD Image') {
            steps {
                script {
                    echo "Building HTTPD Docker image..."
                    sh '''
                        docker build -t ${DOCKER_IMAGE_HTTPD} \
                            -f 3.3httpd.Dockerfile .
                        echo "HTTPD image built successfully"
                    '''
                }
            }
        }
        
        stage('Build MariaDB Image') {
            steps {
                script {
                    echo "Building MariaDB Docker image..."
                    sh '''
                        docker build -t ${DOCKER_IMAGE_MARIADB} \
                            -f 4.1mariadb.dockerfile .
                        echo "MariaDB image built successfully"
                    '''
                }
            }
        }
        
        stage('Test HTTPD Container') {
            steps {
                script {
                    echo "Testing HTTPD container..."
                    sh '''
                        # Run HTTPD container
                        docker run -d --name test-httpd \
                            -p 8080:80 \
                            ${DOCKER_IMAGE_HTTPD}
                        
                        # Wait for container to be ready
                        sleep 5
                        
                        # Test if server is running
                        curl -f http://localhost:8080/ || exit 1
                        
                        # Cleanup
                        docker stop test-httpd
                        docker rm test-httpd
                        
                        echo "HTTPD container test passed"
                    '''
                }
            }
        }
        
        stage('Test MariaDB Container') {
            steps {
                script {
                    echo "Testing MariaDB container..."
                    sh '''
                        # Run MariaDB container
                        docker run -d --name test-mariadb \
                            -e MYSQL_ROOT_PASSWORD=root_password \
                            ${DOCKER_IMAGE_MARIADB}
                        
                        # Wait for database to be ready
                        sleep 10
                        
                        # Test database connectivity
                        docker exec test-mariadb \
                            mysqladmin ping -h localhost -u root -proot_password || exit 1
                        
                        # Cleanup
                        docker stop test-mariadb
                        docker rm test-mariadb
                        
                        echo "MariaDB container test passed"
                    '''
                }
            }
        }
        
        stage('Push to Registry') {
            when {
                branch 'master'
            }
            steps {
                script {
                    echo "Pushing images to Docker registry..."
                    sh '''
                        # Login to Docker registry
                        echo ${DOCKER_REGISTRY_PSW} | docker login -u ${DOCKER_REGISTRY_USR} --password-stdin
                        
                        # Tag images
                        docker tag ${DOCKER_IMAGE_HTTPD} ${REGISTRY_URL}/${DOCKER_IMAGE_HTTPD}
                        docker tag ${DOCKER_IMAGE_MARIADB} ${REGISTRY_URL}/${DOCKER_IMAGE_MARIADB}
                        
                        # Push images
                        docker push ${REGISTRY_URL}/${DOCKER_IMAGE_HTTPD}
                        docker push ${REGISTRY_URL}/${DOCKER_IMAGE_MARIADB}
                        
                        # Logout
                        docker logout
                        
                        echo "Images pushed successfully"
                    '''
                }
            }
        }
        
        stage('Clean up Images') {
            steps {
                script {
                    echo "Cleaning up local Docker images..."
                    sh '''
                        docker rmi -f ${DOCKER_IMAGE_HTTPD} || true
                        docker rmi -f ${DOCKER_IMAGE_MARIADB} || true
                        echo "Cleanup completed"
                    '''
                }
            }
        }
    }
    
    post {
        always {
            script {
                echo "Pipeline execution completed"
                // Clean up any remaining test containers
                sh '''
                    docker ps -a | grep test- | awk '{print $1}' | xargs docker rm -f || true
                '''
            }
        }
        success {
            echo "✓ Pipeline succeeded!"
        }
        failure {
            echo "✗ Pipeline failed!"
        }
        unstable {
            echo "⚠ Pipeline is unstable"
        }
    }
}
