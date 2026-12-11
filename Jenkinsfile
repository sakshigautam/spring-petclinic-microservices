
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out source code'
                checkout scm
            }
        }

        stage('Check Environment') {
            steps {
                bat '''
                    java -version
                    git --version
                    docker --version
                    docker info
                '''
            }
        }

        stage('Build and Test') {
            steps {
                echo 'Building application using Maven'
                bat '''
                    chmod +x mvnw
                    ./mvnw -B clean verify
                '''
            }
            post {
                always {
                    junit '**/target/surefire-reports/*.xml'
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'Running SonarQube analysis'
        
                withSonarQubeEnv('MySonarQube') {
                    bat '''
                        mvnw.cmd -B install ^
                        org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar ^
                        -Dsonar.projectKey=spring-petclinic-ci-project-scan^
                        -Dsonar.projectName=spring-petclinic-ci-project-scan^
                    '''
                }
            }
        }


        stage('Build Docker Images') {
            steps {
                echo 'Building Docker images for microservices'
                bat '''
                    ./mvnw -B install -DskipTests \
                        -P buildDocker
                '''
            }
        }

       
        stage('Trivy Scan Images') {
            steps {
                script {
                    echo 'Discovering PetClinic Docker images'

                    bat '''
                        docker images --format "{{.Repository}}:{{.Tag}}" > petclinic-images.txt
                    '''

                    def images = readFile('petclinic-images.txt')
                        .readLines()
                        .collect { it.trim() }
                        .findAll {
                            it &&
                            it.toLowerCase().contains('petclinic') &&
                            !it.contains('<none>')
                        }
                        .unique()

                    if (images.isEmpty()) {
                        error('No PetClinic Docker images found. Check image names and tags.')
                    }

                    echo "Found ${images.size()} PetClinic images:"
                    images.each { echo " - ${it}" }

                    def failedImages = []

                    for (imageName in images) {
                        def reportName = imageName
                            .replaceAll('[^A-Za-z0-9_.-]', '_') +
                            '_trivy_scan.txt'

                        echo "Scanning image: ${imageName}"

                        def scanStatus = bat(
                            returnStatus: true,
                            script: """
                                @echo off
                                trivy.exe image ^
                                --exit-code 1 ^
                                --severity CRITICAL,HIGH ^
                                --format table ^
                                --output "${reportName}" ^
                                "${imageName}"
                            """
                        )

                        if (fileExists(reportName)) {
                            echo "Trivy report for ${imageName}:"
                            bat "type \"${reportName}\""
                        }

                        if (scanStatus != 0) {
                            failedImages.add(imageName)
                            echo "Trivy scan failed or vulnerabilities were found: ${imageName}"
                        } else {
                            echo "Trivy scan passed: ${imageName}"
                        }
                    }

                    archiveArtifacts(
                        artifacts: '*_trivy_scan.txt',
                        allowEmptyArchive: true
                    )

                    if (!failedImages.isEmpty()) {
                        error("Trivy detected vulnerabilities or scan errors in: ${failedImages.join(', ')}")
                    }
                }
            }
        }

    }

    
            stage('Push Docker Images to Docker Hub') {
                steps {
                    script {
                        withCredentials([
                            usernamePassword(
                                credentialsId: 'dockerhub-credentials',
                                usernameVariable: 'DOCKERHUB_USERNAME',
                                passwordVariable: 'DOCKERHUB_TOKEN'
                            )
                        ]) {
            
                            try {
                                echo 'Logging in to Docker Hub'
            
                                bat '''
                                    @echo off
                                    echo %DOCKERHUB_TOKEN% | docker login ^
                                        --username "%DOCKERHUB_USERNAME%" ^
                                        --password-stdin
                                '''
            
                                echo 'Discovering PetClinic Docker images'
            
                                def images = readFile('petclinic-images.txt')
                                    .readLines()
                                    .collect { it.trim() }
                                    .findAll {
                                        it &&
                                        it.toLowerCase().contains('petclinic') &&
                                        !it.contains('<none>')
                                    }
                                    .unique()
            
                                for (imageName in images) {
            
                                    def separator = imageName.lastIndexOf(':')
            
                                    if (separator == -1) {
                                        error("Image does not have a tag: ${imageName}")
                                    }
            
                                    def repository = imageName.substring(0, separator)
                                    def sourceTag = imageName.substring(separator + 1)
            
                                    def imageShortName = repository.tokenize('/').last()
                                        .toLowerCase()
                                        .replaceAll('[^a-z0-9_.-]', '-')
            
                                    def targetTag = "${imageShortName}-${sourceTag}-${env.BUILD_NUMBER}"
            
                                    def dockerHubImage =
                                        "${env.DOCKERHUB_USERNAME}/spring-petclinic:${targetTag}"
            
                                    echo "Tagging image: ${imageName}"
                                    echo "Docker Hub image: ${dockerHubImage}"
            
                                    bat """
                                        docker tag "${imageName}" "${dockerHubImage}"
                                    """
            
                                    echo "Pushing image: ${dockerHubImage}"
            
                                    bat """
                                        docker push "${dockerHubImage}"
                                    """
                                }
            
                                echo 'All PetClinic images pushed successfully to Docker Hub'
            
                            } finally {
                                echo 'Logging out from Docker Hub'
            
                                bat(
                                    returnStatus: true,
                                    script: 'docker logout'
                                )
                            }
                        }
                    }
                }
            }

    

    post {
        success {
            echo 'CI Pipeline completed successfully!'
        }

        failure {
            echo 'CI Pipeline failed. Please check the logs.'
        }

        always {
            echo 'CI Pipeline execution finished.'
        }
    }
}
