pipeline {
    agent any

    environment {
        IMAGE = 'localhost:5001/todo-api'
    }

    triggers {
        pollSCM('* * * * *')   // har minute GitHub check karo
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
        stage('Deploy') {
            steps {
                withKubeConfig([credentialsId: 'kubeconfig']) {
                    script {
                        try {
                            sh 'sed "s/IMAGE_TAG/$TAG/g" k8s.yaml | kubectl apply -n todo -f -'
                            sh 'kubectl rollout status deployment/todo-api -n todo --timeout=60s'
                        } catch (err) {
                            sh 'kubectl rollout undo deployment/todo-api -n todo'
                            error 'Naya version fail hua, purana wapas laga diya'
                        }
                    }
                }
            }
        }
    }
}
