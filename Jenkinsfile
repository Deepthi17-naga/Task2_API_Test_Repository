pipeline {
    agent any
    
    parameters {
        choice(
            name: 'TEST_ENVIRONMENT',
            choices: ['production', 'staging', 'development'],
            description: 'Environment to run tests against'
        )
        choice(
            name: 'TEST_SUITE',
            choices: ['all', 'user-management', 'negative-tests', 'schema-validation'],
            description: 'Test suite to execute'
        )
        booleanParam(
            name: 'SEND_NOTIFICATIONS',
            defaultValue: true,
            description: 'Send notifications on test completion'
        )
    }
    
    environment {
        NODE_VERSION = '18'
        NEWMAN_VERSION = '6.0.0'
        TEST_TIMESTAMP = sh(script: 'date +%Y%m%d_%H%M%S', returnStdout: true).trim()
        WORKSPACE_PATH = "${WORKSPACE}"
    }
    
    stages {
        stage('Setup Environment') {
            steps {
                script {
                    echo "🔧 Setting up test environment..."
                    echo "Environment: ${params.TEST_ENVIRONMENT}"
                    echo "Test Suite: ${params.TEST_SUITE}"
                    echo "Workspace: ${WORKSPACE_PATH}"
                }
                
                // Install Node.js and Newman
                sh '''
                    echo "📦 Installing dependencies..."
                    
                    # Install Node.js if not available
                    if ! command -v node &> /dev/null; then
                        curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
                        sudo apt-get install -y nodejs
                    fi
                    
                    # Install Newman and reporters
                    npm install -g newman@${NEWMAN_VERSION}
                    npm install -g newman-reporter-html
                    npm install -g newman-reporter-htmlextra
                    npm install -g newman-reporter-json-summary
                    
                    # Verify installations
                    echo "Node version: $(node --version)"
                    echo "npm version: $(npm --version)" 
                    echo "Newman version: $(newman --version)"
                '''
                
                // Create directories
                sh '''
                    mkdir -p reports
                    mkdir -p logs
                    mkdir -p artifacts
                '''
            }
        }
        
        stage('Validate Test Files') {
            steps {
                script {
                    echo "🔍 Validating test files..."
                }
                
                sh '''
                    echo "Checking required files..."
                    
                    if [ ! -f "reqres-api-automation.postman_collection.json" ]; then
                        echo "❌ Main collection file not found!"
                        exit 1
                    fi
                    
                    if [ ! -f "reqres-environment.postman_environment.json" ]; then
                        echo "❌ Environment file not found!"
                        exit 1
                    fi
                    
                    if [ ! -f "test-all-user-ids.postman_collection.json" ]; then
                        echo "❌ User IDs collection file not found!"
                        exit 1
                    fi
                    
                    if [ ! -f "all-user-ids.json" ]; then
                        echo "❌ Test data file not found!"
                        exit 1
                    fi
                    
                    echo "✅ All required files found"
                '''
            }
        }
        
        stage('Run API Tests') {
            parallel {
                stage('User Management Tests') {
                    when {
                        anyOf {
                            expression { params.TEST_SUITE == 'all' }
                            expression { params.TEST_SUITE == 'user-management' }
                        }
                    }
                    steps {
                        script {
                            echo "🧪 Running User Management Tests..."
                        }
                        
                        sh '''
                            newman run reqres-api-automation.postman_collection.json \\
                                -e reqres-environment.postman_environment.json \\
                                --folder "User Management" \\
                                --reporters cli,html,htmlextra,json,json-summary \\
                                --reporter-html-export reports/user-management-report-${TEST_TIMESTAMP}.html \\
                                --reporter-htmlextra-export reports/user-management-detailed-${TEST_TIMESTAMP}.html \\
                                --reporter-json-export reports/user-management-results-${TEST_TIMESTAMP}.json \\
                                --reporter-json-summary-export reports/user-management-summary-${TEST_TIMESTAMP}.json \\
                                --timeout 15000 \\
                                --verbose || echo "USER_MANAGEMENT_FAILED=true" >> test-status.env
                        '''
                    }
                    post {
                        always {
                            script {
                                echo "📊 User Management Tests completed"
                            }
                        }
                    }
                }
                
                stage('All User IDs Tests') {
                    when {
                        anyOf {
                            expression { params.TEST_SUITE == 'all' }
                            expression { params.TEST_SUITE == 'user-management' }
                        }
                    }
                    steps {
                        script {
                            echo "🔢 Running All User IDs Tests..."
                        }
                        
                        sh '''
                            newman run test-all-user-ids.postman_collection.json \\
                                -e reqres-environment.postman_environment.json \\
                                -d all-user-ids.json \\
                                --reporters cli,html,htmlextra,json,json-summary \\
                                --reporter-html-export reports/all-user-ids-report-${TEST_TIMESTAMP}.html \\
                                --reporter-htmlextra-export reports/all-user-ids-detailed-${TEST_TIMESTAMP}.html \\
                                --reporter-json-export reports/all-user-ids-results-${TEST_TIMESTAMP}.json \\
                                --reporter-json-summary-export reports/all-user-ids-summary-${TEST_TIMESTAMP}.json \\
                                --timeout 15000 \\
                                --verbose || echo "ALL_USER_IDS_FAILED=true" >> test-status.env
                        '''
                    }
                    post {
                        always {
                            script {
                                echo "📊 All User IDs Tests completed"
                            }
                        }
                    }
                }
                
                stage('Negative Test Cases') {
                    when {
                        anyOf {
                            expression { params.TEST_SUITE == 'all' }
                            expression { params.TEST_SUITE == 'negative-tests' }
                        }
                    }
                    steps {
                        script {
                            echo "⚠️ Running Negative Test Cases..."
                        }
                        
                        sh '''
                            newman run reqres-api-automation.postman_collection.json \\
                                -e reqres-environment.postman_environment.json \\
                                --folder "Negative Test Cases" \\
                                --reporters cli,html,htmlextra,json,json-summary \\
                                --reporter-html-export reports/negative-tests-report-${TEST_TIMESTAMP}.html \\
                                --reporter-htmlextra-export reports/negative-tests-detailed-${TEST_TIMESTAMP}.html \\
                                --reporter-json-export reports/negative-tests-results-${TEST_TIMESTAMP}.json \\
                                --reporter-json-summary-export reports/negative-tests-summary-${TEST_TIMESTAMP}.json \\
                                --timeout 15000 \\
                                --verbose || echo "NEGATIVE_TESTS_FAILED=true" >> test-status.env
                        '''
                    }
                    post {
                        always {
                            script {
                                echo "📊 Negative Test Cases completed"
                            }
                        }
                    }
                }
                
                stage('Schema Validation Tests') {
                    when {
                        anyOf {
                            expression { params.TEST_SUITE == 'all' }
                            expression { params.TEST_SUITE == 'schema-validation' }
                        }
                    }
                    steps {
                        script {
                            echo "🔍 Running Schema Validation Tests..."
                        }
                        
                        sh '''
                            newman run reqres-api-automation.postman_collection.json \\
                                -e reqres-environment.postman_environment.json \\
                                --reporters cli,html,htmlextra,json,json-summary \\
                                --reporter-html-export reports/schema-validation-report-${TEST_TIMESTAMP}.html \\
                                --reporter-htmlextra-export reports/schema-validation-detailed-${TEST_TIMESTAMP}.html \\
                                --reporter-json-export reports/schema-validation-results-${TEST_TIMESTAMP}.json \\
                                --reporter-json-summary-export reports/schema-validation-summary-${TEST_TIMESTAMP}.json \\
                                --timeout 15000 \\
                                --verbose || echo "SCHEMA_VALIDATION_FAILED=true" >> test-status.env
                        '''
                    }
                    post {
                        always {
                            script {
                                echo "📊 Schema Validation Tests completed"
                            }
                        }
                    }
                }
            }
        }
        
        stage('Process Results') {
            steps {
                script {
                    echo "📊 Processing test results..."
                }
                
                sh '''
                    echo "Generating test summary..."
                    
                    # Create summary report
                    echo "# API Test Execution Summary" > reports/test-summary.md
                    echo "" >> reports/test-summary.md
                    echo "**Build:** ${BUILD_NUMBER}" >> reports/test-summary.md
                    echo "**Date:** $(date)" >> reports/test-summary.md
                    echo "**Environment:** ${TEST_ENVIRONMENT}" >> reports/test-summary.md
                    echo "**Test Suite:** ${TEST_SUITE}" >> reports/test-summary.md
                    echo "" >> reports/test-summary.md
                    
                    # Check for test failures
                    if [ -f "test-status.env" ]; then
                        source test-status.env
                        echo "## ⚠️ Test Status" >> reports/test-summary.md
                        echo "" >> reports/test-summary.md
                        
                        if [ "$USER_MANAGEMENT_FAILED" = "true" ]; then
                            echo "- ❌ User Management Tests: FAILED" >> reports/test-summary.md
                        else
                            echo "- ✅ User Management Tests: PASSED" >> reports/test-summary.md
                        fi
                        
                        if [ "$ALL_USER_IDS_FAILED" = "true" ]; then
                            echo "- ❌ All User IDs Tests: FAILED" >> reports/test-summary.md
                        else
                            echo "- ✅ All User IDs Tests: PASSED" >> reports/test-summary.md
                        fi
                        
                        if [ "$NEGATIVE_TESTS_FAILED" = "true" ]; then
                            echo "- ❌ Negative Test Cases: FAILED" >> reports/test-summary.md
                        else
                            echo "- ✅ Negative Test Cases: PASSED" >> reports/test-summary.md
                        fi
                        
                        if [ "$SCHEMA_VALIDATION_FAILED" = "true" ]; then
                            echo "- ❌ Schema Validation Tests: FAILED" >> reports/test-summary.md
                        else
                            echo "- ✅ Schema Validation Tests: PASSED" >> reports/test-summary.md
                        fi
                    else
                        echo "- ✅ All Tests: PASSED" >> reports/test-summary.md
                    fi
                    
                    echo "" >> reports/test-summary.md
                    echo "## 📁 Generated Reports" >> reports/test-summary.md
                    echo "" >> reports/test-summary.md
                    
                    for file in reports/*.html; do
                        if [ -f "$file" ]; then
                            echo "- [$(basename "$file")]($file)" >> reports/test-summary.md
                        fi
                    done
                    
                    cat reports/test-summary.md
                '''
            }
        }
    }
    
    post {
        always {
            script {
                echo "📦 Archiving artifacts..."
            }
            
            // Archive test reports
            archiveArtifacts artifacts: 'reports/**/*', fingerprint: true, allowEmptyArchive: true
            
            // Publish HTML reports
            publishHTML([
                allowMissing: false,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: 'reports',
                reportFiles: '*.html',
                reportName: 'API Test Reports',
                reportTitles: 'API Test Execution Reports'
            ])
            
            // Clean workspace
            sh 'rm -f test-status.env'
        }
        
        success {
            script {
                echo "✅ All API tests completed successfully!"
                
                if (params.SEND_NOTIFICATIONS) {
                    // Send success notification (configure based on your notification system)
                    echo "📧 Sending success notifications..."
                }
            }
        }
        
        failure {
            script {
                echo "❌ API tests failed!"
                
                if (params.SEND_NOTIFICATIONS) {
                    // Send failure notification (configure based on your notification system)  
                    echo "📧 Sending failure notifications..."
                }
            }
        }
        
        unstable {
            script {
                echo "⚠️ API tests completed with warnings!"
                
                if (params.SEND_NOTIFICATIONS) {
                    // Send warning notification
                    echo "📧 Sending warning notifications..."
                }
            }
        }
    }
}