pipeline {
    agent any

    environment {
        APP_NAME = 'shopcalc-13'
        IMAGE    = "shopcalc-13:${BUILD_NUMBER}"
        REG_NO   = 'FA23-BSE-013'
        APP_PORT = '8013'
    }

    options {
        skipDefaultCheckout()
        timeout(time: 20, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '5'))
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B -DskipTests package'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        stage('Docker Build') {
            steps {
                sh 'docker build -t $IMAGE .'
            }
        }

        stage('Approval') {
            options {
                timeout(time: 5, unit: 'MINUTES')
            }
            steps {
                input message: "Deploy build #${BUILD_NUMBER} (${IMAGE}) to port ${APP_PORT}?", ok: 'Deploy'
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f $APP_NAME || true
                    docker run -d --name $APP_NAME -p ${APP_PORT}:8080 -e REG_NO=$REG_NO $IMAGE
                '''
            }
        }

        stage('Smoke Test') {
            steps {
                sh '''
                    sleep 5
                    curl -fsS http://localhost:${APP_PORT}/
                    curl -fsS "http://localhost:${APP_PORT}/score?x=5" | grep -x 30
                    curl -fsS "http://localhost:${APP_PORT}/score?x=0" | grep -x 0
                '''
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${IMAGE} is running on port ${APP_PORT}"
        }
        failure {
            echo 'FAILED: open the red stage and read its log'
        }
        always {
            sh 'docker image prune -f || true'
        }
    }
}
