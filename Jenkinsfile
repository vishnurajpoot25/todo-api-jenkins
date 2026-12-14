pipeline {
    agent any

    environment {
        IMAGE = 'localhost:5001/todo-api'
    }

    stages {
        stage('Test') {
            agent {
                docker { image 'node:22-alpine'; reuseNode true }
            }
            steps {
                sh 'npm ci'
                sh 'npm test'
            }
        }
        stage('Docker Image') {
            steps {
                script {
                    env.TAG = "${env.BUILD_NUMBER}-" + sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
                }
                sh 'docker build -t $IMAGE:$TAG .'
                sh 'docker push $IMAGE:$TAG'
            }
        }
    }
}
