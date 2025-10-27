# ☁️ Cloud Function API Validation Guide

## 📋 Overview

This comprehensive guide demonstrates how to validate API endpoints deployed on **AWS Lambda** and **Azure Functions** using Postman collections and Newman CLI automation. Cloud function APIs present unique testing challenges including cold starts, authentication, environment variables, and deployment validation.

## 🎯 Cloud Function Testing Objectives

### Key Validation Areas
- ✅ **Function Deployment Status** - Verify successful deployment
- ✅ **Cold Start Performance** - Measure initialization times
- ✅ **Authentication & Authorization** - Validate security mechanisms
- ✅ **Environment Variables** - Confirm configuration
- ✅ **Error Handling** - Test failure scenarios
- ✅ **Resource Limits** - Validate memory and timeout constraints
- ✅ **Integration Testing** - Verify external service connections
- ✅ **Monitoring & Logging** - Confirm observability features

---

## 🚀 AWS Lambda API Validation

### 1. AWS Lambda Postman Collection

#### Collection: `aws-lambda-api-validation.postman_collection.json`

```json
{
  "info": {
    "name": "AWS Lambda API Validation",
    "description": "Comprehensive testing for API endpoints deployed on AWS Lambda",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "auth": {
    "type": "awsv4",
    "awsv4": [
      {
        "key": "accessKey",
        "value": "{{aws_access_key}}",
        "type": "string"
      },
      {
        "key": "secretKey", 
        "value": "{{aws_secret_key}}",
        "type": "string"
      },
      {
        "key": "region",
        "value": "{{aws_region}}",
        "type": "string"
      },
      {
        "key": "service",
        "value": "execute-api",
        "type": "string"
      }
    ]
  },
  "item": [
    {
      "name": "Lambda Function Health Check",
      "item": [
        {
          "name": "Health Check - Cold Start",
          "event": [
            {
              "listen": "prerequest",
              "script": {
                "exec": [
                  "// Record cold start test timestamp",
                  "pm.globals.set('cold_start_time', Date.now());"
                ]
              }
            },
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Health Check",
                  "console.log('🔍 AWS Lambda Health Check - Cold Start Test');",
                  "",
                  "pm.test('Status code is 200 OK', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Cold start response time acceptable', function () {",
                  "    // Cold start should complete within 10 seconds",
                  "    pm.expect(pm.response.responseTime).to.be.below(10000);",
                  "    console.log(`❄️ Cold start time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('Response contains Lambda metadata', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson).to.have.property('requestId');",
                  "    pm.expect(responseJson).to.have.property('timestamp');",
                  "    ",
                  "    console.log(`📋 Request ID: ${responseJson.requestId}`);",
                  "});",
                  "",
                  "pm.test('AWS Lambda headers present', function () {",
                  "    pm.expect(pm.response.headers.has('x-amzn-requestid')).to.be.true;",
                  "    pm.expect(pm.response.headers.has('x-amz-apigw-id')).to.be.true;",
                  "    ",
                  "    console.log('✅ AWS API Gateway headers validated');",
                  "});",
                  "",
                  "// Store metrics for reporting",
                  "pm.globals.set('lambda_cold_start_time', pm.response.responseTime);"
                ]
              }
            }
          ],
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{lambda_api_url}}/health",
              "host": ["{{lambda_api_url}}"],
              "path": ["health"]
            }
          }
        },
        {
          "name": "Health Check - Warm Start",
          "event": [
            {
              "listen": "prerequest",
              "script": {
                "exec": [
                  "// Wait 1 second then test warm start",
                  "setTimeout(function(){}, 1000);"
                ]
              }
            },
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Warm Start",
                  "console.log('🔥 AWS Lambda Health Check - Warm Start Test');",
                  "",
                  "pm.test('Status code is 200 OK', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Warm start response time optimal', function () {",
                  "    // Warm start should be much faster (< 1 second)",
                  "    pm.expect(pm.response.responseTime).to.be.below(1000);",
                  "    console.log(`🔥 Warm start time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('Performance improvement from cold start', function () {",
                  "    const coldStartTime = pm.globals.get('lambda_cold_start_time');",
                  "    const warmStartTime = pm.response.responseTime;",
                  "    ",
                  "    pm.expect(warmStartTime).to.be.below(coldStartTime);",
                  "    ",
                  "    const improvement = ((coldStartTime - warmStartTime) / coldStartTime * 100).toFixed(2);",
                  "    console.log(`📈 Performance improvement: ${improvement}%`);",
                  "});",
                  "",
                  "// Store warm start metrics",
                  "pm.globals.set('lambda_warm_start_time', pm.response.responseTime);"
                ]
              }
            }
          ],
          "request": {
            "method": "GET", 
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{lambda_api_url}}/health",
              "host": ["{{lambda_api_url}}"],
              "path": ["health"]
            }
          }
        }
      ]
    },
    {
      "name": "Lambda CRUD Operations",
      "item": [
        {
          "name": "Create User - Lambda",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Create User",
                  "console.log('➕ AWS Lambda - Create User API Test');",
                  "",
                  "pm.test('Status code is 201 Created', function () {",
                  "    pm.response.to.have.status(201);",
                  "});",
                  "",
                  "pm.test('Response time under 5 seconds', function () {",
                  "    pm.expect(pm.response.responseTime).to.be.below(5000);",
                  "    console.log(`⏱️ Create user response time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('Lambda execution context present', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson).to.have.property('lambdaContext');",
                  "    pm.expect(responseJson.lambdaContext).to.have.property('functionName');",
                  "    pm.expect(responseJson.lambdaContext).to.have.property('functionVersion');",
                  "    pm.expect(responseJson.lambdaContext).to.have.property('memoryLimitInMB');",
                  "    ",
                  "    console.log(`🔧 Function: ${responseJson.lambdaContext.functionName}`);",
                  "    console.log(`📦 Version: ${responseJson.lambdaContext.functionVersion}`);",
                  "    console.log(`💾 Memory: ${responseJson.lambdaContext.memoryLimitInMB}MB`);",
                  "});",
                  "",
                  "pm.test('User data validation', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson.user).to.have.property('id');",
                  "    pm.expect(responseJson.user).to.have.property('name');",
                  "    pm.expect(responseJson.user).to.have.property('email');",
                  "    pm.expect(responseJson.user).to.have.property('createdAt');",
                  "    ",
                  "    // Store user ID for subsequent tests",
                  "    pm.globals.set('lambda_user_id', responseJson.user.id);",
                  "});",
                  "",
                  "pm.test('AWS CloudWatch logs reference', function () {",
                  "    const responseJson = pm.response.json();",
                  "    if (responseJson.logGroupName) {",
                  "        pm.expect(responseJson.logGroupName).to.include('/aws/lambda/');",
                  "        console.log(`📋 CloudWatch Logs: ${responseJson.logGroupName}`);",
                  "    }",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              },
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"name\": \"{{lambda_test_user_name}}\",\n  \"email\": \"{{lambda_test_user_email}}\",\n  \"department\": \"Engineering\"\n}"
            },
            "url": {
              "raw": "{{lambda_api_url}}/users",
              "host": ["{{lambda_api_url}}"],
              "path": ["users"]
            }
          }
        },
        {
          "name": "Get User - Lambda",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Get User",
                  "console.log('📖 AWS Lambda - Get User API Test');",
                  "",
                  "pm.test('Status code is 200 OK', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Response time optimal for warm Lambda', function () {",
                  "    pm.expect(pm.response.responseTime).to.be.below(2000);",
                  "    console.log(`⏱️ Get user response time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('User data retrieved successfully', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson.user).to.have.property('id');",
                  "    pm.expect(responseJson.user).to.have.property('name');",
                  "    pm.expect(responseJson.user).to.have.property('email');",
                  "    ",
                  "    console.log(`👤 Retrieved user: ${responseJson.user.name}`);",
                  "});",
                  "",
                  "pm.test('Lambda execution metrics', function () {",
                  "    const responseJson = pm.response.json();",
                  "    if (responseJson.executionMetrics) {",
                  "        pm.expect(responseJson.executionMetrics).to.have.property('duration');",
                  "        pm.expect(responseJson.executionMetrics).to.have.property('billedDuration');",
                  "        pm.expect(responseJson.executionMetrics).to.have.property('memoryUsed');",
                  "        ",
                  "        console.log(`⏱️ Execution duration: ${responseJson.executionMetrics.duration}ms`);",
                  "        console.log(`💰 Billed duration: ${responseJson.executionMetrics.billedDuration}ms`);",
                  "        console.log(`💾 Memory used: ${responseJson.executionMetrics.memoryUsed}MB`);",
                  "    }",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{lambda_api_url}}/users/{{lambda_user_id}}",
              "host": ["{{lambda_api_url}}"],
              "path": ["users", "{{lambda_user_id}}"]
            }
          }
        }
      ]
    },
    {
      "name": "Lambda Error Handling",
      "item": [
        {
          "name": "Test Lambda Timeout",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Timeout Handling",
                  "console.log('⏰ AWS Lambda - Timeout Test');",
                  "",
                  "pm.test('Timeout handled gracefully', function () {",
                  "    // Should return 504 Gateway Timeout or 500 Internal Server Error",
                  "    pm.expect(pm.response.code).to.be.oneOf([500, 504]);",
                  "});",
                  "",
                  "pm.test('Error response structure', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson).to.have.property('error');",
                  "    pm.expect(responseJson.error).to.have.property('type');",
                  "    pm.expect(responseJson.error).to.have.property('message');",
                  "    ",
                  "    console.log(`❌ Error type: ${responseJson.error.type}`);",
                  "});",
                  "",
                  "pm.test('AWS error headers present', function () {",
                  "    if (pm.response.code === 504) {",
                  "        pm.expect(pm.response.headers.has('x-amzn-errortype')).to.be.true;",
                  "    }",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"operation\": \"simulate_timeout\",\n  \"duration\": 35000\n}"
            },
            "url": {
              "raw": "{{lambda_api_url}}/test/timeout",
              "host": ["{{lambda_api_url}}"],
              "path": ["test", "timeout"]
            }
          }
        },
        {
          "name": "Test Lambda Memory Limit",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Memory Limit Test",
                  "console.log('💾 AWS Lambda - Memory Limit Test');",
                  "",
                  "pm.test('Memory limit handled properly', function () {",
                  "    // Should return error when memory exceeded",
                  "    pm.expect(pm.response.code).to.be.oneOf([500, 502]);",
                  "});",
                  "",
                  "pm.test('Memory error details', function () {",
                  "    const responseJson = pm.response.json();",
                  "    if (responseJson.error) {",
                  "        pm.expect(responseJson.error.type).to.include('Memory');",
                  "        console.log(`💾 Memory error: ${responseJson.error.message}`);",
                  "    }",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"operation\": \"consume_memory\",\n  \"size_mb\": 1024\n}"
            },
            "url": {
              "raw": "{{lambda_api_url}}/test/memory",
              "host": ["{{lambda_api_url}}"],
              "path": ["test", "memory"]
            }
          }
        }
      ]
    },
    {
      "name": "Lambda Security Testing",
      "item": [
        {
          "name": "Test IAM Authentication",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: IAM Authentication",
                  "console.log('🔐 AWS Lambda - IAM Authentication Test');",
                  "",
                  "pm.test('IAM authentication successful', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('AWS signature headers validated', function () {",
                  "    // Check that request was properly signed",
                  "    const authHeader = pm.request.headers.get('Authorization');",
                  "    pm.expect(authHeader).to.include('AWS4-HMAC-SHA256');",
                  "    ",
                  "    console.log('✅ AWS Signature v4 authentication used');",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{lambda_api_url}}/secure/profile",
              "host": ["{{lambda_api_url}}"],
              "path": ["secure", "profile"]
            }
          }
        },
        {
          "name": "Test Without Authentication",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AWS LAMBDA VALIDATION: Authentication Required",
                  "console.log('🚫 AWS Lambda - No Authentication Test');",
                  "",
                  "pm.test('Authentication required', function () {",
                  "    pm.expect(pm.response.code).to.be.oneOf([401, 403]);",
                  "});",
                  "",
                  "pm.test('Proper error message', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson.message).to.include('Unauthorized');",
                  "    ",
                  "    console.log('✅ Proper authentication error handling');",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "auth": {
              "type": "noauth"
            },
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{lambda_api_url}}/secure/profile",
              "host": ["{{lambda_api_url}}"],
              "path": ["secure", "profile"]
            }
          }
        }
      ]
    }
  ]
}
```

### 2. AWS Lambda Environment Configuration

#### Environment: `aws-lambda-environment.postman_environment.json`

```json
{
  "id": "aws-lambda-env-id",
  "name": "AWS Lambda API Environment",
  "values": [
    {
      "key": "lambda_api_url",
      "value": "https://your-api-gateway-id.execute-api.us-east-1.amazonaws.com/prod",
      "description": "AWS API Gateway URL for Lambda functions",
      "enabled": true
    },
    {
      "key": "aws_region",
      "value": "us-east-1",
      "description": "AWS region where Lambda is deployed",
      "enabled": true
    },
    {
      "key": "aws_access_key",
      "value": "",
      "description": "AWS Access Key ID (use environment variable or secrets)",
      "enabled": true
    },
    {
      "key": "aws_secret_key",
      "value": "",
      "description": "AWS Secret Access Key (use environment variable or secrets)",
      "enabled": true
    },
    {
      "key": "lambda_function_name",
      "value": "api-handler-function",
      "description": "Name of the Lambda function",
      "enabled": true
    },
    {
      "key": "lambda_test_user_name",
      "value": "Lambda Test User",
      "description": "Test user name for Lambda API testing",
      "enabled": true
    },
    {
      "key": "lambda_test_user_email",
      "value": "lambda.test@example.com",
      "description": "Test user email for Lambda API testing",
      "enabled": true
    },
    {
      "key": "cloudwatch_log_group",
      "value": "/aws/lambda/api-handler-function",
      "description": "CloudWatch log group for Lambda function",
      "enabled": true
    }
  ]
}
```

### 3. AWS Lambda CI/CD Integration

#### GitHub Actions for Lambda Testing: `.github/workflows/aws-lambda-tests.yml`

```yaml
name: AWS Lambda API Testing

on:
  push:
    branches: [main, develop]
  workflow_dispatch:
    inputs:
      lambda_function_name:
        description: 'Lambda function name to test'
        required: true
        default: 'api-handler-function'
      test_environment:
        description: 'Environment to test'
        required: true
        default: 'staging'
        type: choice
        options:
          - staging
          - production

env:
  AWS_REGION: us-east-1
  LAMBDA_FUNCTION_NAME: ${{ github.event.inputs.lambda_function_name || 'api-handler-function' }}

jobs:
  lambda-deployment-check:
    name: Verify Lambda Deployment
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Configure AWS credentials
      uses: aws-actions/configure-aws-credentials@v4
      with:
        aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
        aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
        aws-region: ${{ env.AWS_REGION }}
        
    - name: Verify Lambda function exists
      run: |
        aws lambda get-function --function-name ${{ env.LAMBDA_FUNCTION_NAME }}
        echo "✅ Lambda function ${{ env.LAMBDA_FUNCTION_NAME }} exists"
        
    - name: Get Lambda function details
      id: lambda-info
      run: |
        FUNCTION_INFO=$(aws lambda get-function --function-name ${{ env.LAMBDA_FUNCTION_NAME }})
        FUNCTION_ARN=$(echo $FUNCTION_INFO | jq -r '.Configuration.FunctionArn')
        RUNTIME=$(echo $FUNCTION_INFO | jq -r '.Configuration.Runtime')
        MEMORY=$(echo $FUNCTION_INFO | jq -r '.Configuration.MemorySize')
        TIMEOUT=$(echo $FUNCTION_INFO | jq -r '.Configuration.Timeout')
        
        echo "function-arn=$FUNCTION_ARN" >> $GITHUB_OUTPUT
        echo "runtime=$RUNTIME" >> $GITHUB_OUTPUT
        echo "memory=$MEMORY" >> $GITHUB_OUTPUT
        echo "timeout=$TIMEOUT" >> $GITHUB_OUTPUT
        
        echo "📋 Function Details:"
        echo "  ARN: $FUNCTION_ARN"
        echo "  Runtime: $RUNTIME"
        echo "  Memory: ${MEMORY}MB"
        echo "  Timeout: ${TIMEOUT}s"
        
    - name: Get API Gateway endpoint
      id: api-gateway
      run: |
        # Find API Gateway associated with Lambda
        API_ID=$(aws apigateway get-rest-apis --query "items[?name=='${{ env.LAMBDA_FUNCTION_NAME }}-api'].id" --output text)
        if [ -n "$API_ID" ]; then
          API_URL="https://${API_ID}.execute-api.${{ env.AWS_REGION }}.amazonaws.com/prod"
          echo "api-url=$API_URL" >> $GITHUB_OUTPUT
          echo "✅ API Gateway URL: $API_URL"
        else
          echo "⚠️ No API Gateway found for function"
        fi

  lambda-functional-tests:
    name: Lambda Functional Tests
    runs-on: ubuntu-latest
    needs: lambda-deployment-check
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Setup Node.js
      uses: actions/setup-node@v4
      with:
        node-version: '18'
        
    - name: Install Newman
      run: npm install -g newman newman-reporter-htmlextra
      
    - name: Configure AWS credentials for Newman
      run: |
        echo "Configuring AWS credentials for Postman/Newman"
        # Create temporary environment file with AWS credentials
        cat > temp-aws-env.json << EOF
        {
          "id": "temp-aws-env",
          "name": "Temporary AWS Environment",
          "values": [
            {
              "key": "lambda_api_url",
              "value": "${{ needs.lambda-deployment-check.outputs.api-url || 'https://your-api.execute-api.us-east-1.amazonaws.com/prod' }}",
              "enabled": true
            },
            {
              "key": "aws_region",
              "value": "${{ env.AWS_REGION }}",
              "enabled": true
            },
            {
              "key": "aws_access_key",
              "value": "${{ secrets.AWS_ACCESS_KEY_ID }}",
              "enabled": true
            },
            {
              "key": "aws_secret_key",
              "value": "${{ secrets.AWS_SECRET_ACCESS_KEY }}",
              "enabled": true
            },
            {
              "key": "lambda_function_name",
              "value": "${{ env.LAMBDA_FUNCTION_NAME }}",
              "enabled": true
            }
          ]
        }
        EOF
        
    - name: Run Lambda API Tests
      run: |
        newman run aws-lambda-api-validation.postman_collection.json \
          -e temp-aws-env.json \
          --reporters cli,htmlextra,json \
          --reporter-htmlextra-export reports/lambda-test-results.html \
          --reporter-json-export reports/lambda-test-results.json \
          --timeout 30000 \
          --verbose
          
    - name: Parse test results
      id: test-results
      run: |
        if [ -f "reports/lambda-test-results.json" ]; then
          TOTAL_TESTS=$(jq '.run.stats.tests.total' reports/lambda-test-results.json)
          FAILED_TESTS=$(jq '.run.stats.tests.failed' reports/lambda-test-results.json)
          
          echo "total-tests=$TOTAL_TESTS" >> $GITHUB_OUTPUT
          echo "failed-tests=$FAILED_TESTS" >> $GITHUB_OUTPUT
          
          echo "📊 Test Results:"
          echo "  Total: $TOTAL_TESTS"
          echo "  Failed: $FAILED_TESTS"
        fi
        
    - name: Cleanup sensitive files
      run: |
        rm -f temp-aws-env.json
        
    - name: Upload test reports
      uses: actions/upload-artifact@v4
      if: always()
      with:
        name: lambda-test-reports
        path: reports/
        
    - name: Comment PR with results
      if: github.event_name == 'pull_request'
      uses: actions/github-script@v7
      with:
        script: |
          const totalTests = '${{ steps.test-results.outputs.total-tests }}';
          const failedTests = '${{ steps.test-results.outputs.failed-tests }}';
          
          const comment = `## 🚀 AWS Lambda API Test Results
          
          | Metric | Value |
          |--------|-------|
          | Total Tests | ${totalTests} |
          | Failed Tests | ${failedTests} |
          | Success Rate | ${((totalTests - failedTests) / totalTests * 100).toFixed(1)}% |
          
          ${failedTests === '0' ? '✅ All tests passed!' : '❌ Some tests failed - check the reports'}
          
          📊 Detailed reports are available in the workflow artifacts.`;
          
          github.rest.issues.createComment({
            issue_number: context.issue.number,
            owner: context.repo.owner,
            repo: context.repo.repo,
            body: comment
          });

  lambda-performance-monitoring:
    name: Lambda Performance Monitoring
    runs-on: ubuntu-latest
    needs: lambda-functional-tests
    
    steps:
    - name: Configure AWS credentials
      uses: aws-actions/configure-aws-credentials@v4
      with:
        aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
        aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
        aws-region: ${{ env.AWS_REGION }}
        
    - name: Get Lambda metrics
      run: |
        # Get Lambda function metrics from CloudWatch
        END_TIME=$(date -u +%Y-%m-%dT%H:%M:%S)
        START_TIME=$(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S)
        
        echo "📊 Lambda Performance Metrics (Last Hour):"
        
        # Duration metrics
        DURATION=$(aws cloudwatch get-metric-statistics \
          --namespace AWS/Lambda \
          --metric-name Duration \
          --dimensions Name=FunctionName,Value=${{ env.LAMBDA_FUNCTION_NAME }} \
          --start-time $START_TIME \
          --end-time $END_TIME \
          --period 3600 \
          --statistics Average \
          --query 'Datapoints[0].Average' \
          --output text)
        
        # Error count
        ERRORS=$(aws cloudwatch get-metric-statistics \
          --namespace AWS/Lambda \
          --metric-name Errors \
          --dimensions Name=FunctionName,Value=${{ env.LAMBDA_FUNCTION_NAME }} \
          --start-time $START_TIME \
          --end-time $END_TIME \
          --period 3600 \
          --statistics Sum \
          --query 'Datapoints[0].Sum' \
          --output text)
        
        # Invocation count
        INVOCATIONS=$(aws cloudwatch get-metric-statistics \
          --namespace AWS/Lambda \
          --metric-name Invocations \
          --dimensions Name=FunctionName,Value=${{ env.LAMBDA_FUNCTION_NAME }} \
          --start-time $START_TIME \
          --end-time $END_TIME \
          --period 3600 \
          --statistics Sum \
          --query 'Datapoints[0].Sum' \
          --output text)
        
        echo "  Average Duration: ${DURATION:-0}ms"
        echo "  Total Errors: ${ERRORS:-0}"
        echo "  Total Invocations: ${INVOCATIONS:-0}"
        
        if [ "$ERRORS" != "None" ] && [ "$ERRORS" -gt 0 ]; then
          echo "⚠️ Errors detected in Lambda function"
          ERROR_RATE=$(echo "scale=2; $ERRORS / $INVOCATIONS * 100" | bc)
          echo "  Error Rate: ${ERROR_RATE}%"
        fi
```

---

## 🔷 Azure Functions API Validation

### 1. Azure Functions Postman Collection

#### Collection: `azure-functions-api-validation.postman_collection.json`

```json
{
  "info": {
    "name": "Azure Functions API Validation",
    "description": "Comprehensive testing for API endpoints deployed on Azure Functions",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "auth": {
    "type": "apikey",
    "apikey": [
      {
        "key": "value",
        "value": "{{azure_function_key}}",
        "type": "string"
      },
      {
        "key": "key",
        "value": "x-functions-key",
        "type": "string"
      }
    ]
  },
  "item": [
    {
      "name": "Azure Function Health Check",
      "item": [
        {
          "name": "Health Check - Cold Start",
          "event": [
            {
              "listen": "prerequest",
              "script": {
                "exec": [
                  "// Record cold start test timestamp",
                  "pm.globals.set('azure_cold_start_time', Date.now());"
                ]
              }
            },
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AZURE FUNCTIONS VALIDATION: Health Check",
                  "console.log('🔍 Azure Functions Health Check - Cold Start Test');",
                  "",
                  "pm.test('Status code is 200 OK', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Cold start response time acceptable', function () {",
                  "    // Cold start should complete within 15 seconds",
                  "    pm.expect(pm.response.responseTime).to.be.below(15000);",
                  "    console.log(`❄️ Cold start time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('Response contains Azure metadata', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson).to.have.property('invocationId');",
                  "    pm.expect(responseJson).to.have.property('timestamp');",
                  "    ",
                  "    console.log(`📋 Invocation ID: ${responseJson.invocationId}`);",
                  "});",
                  "",
                  "pm.test('Azure Functions headers present', function () {",
                  "    pm.expect(pm.response.headers.has('x-azure-ref')).to.be.true;",
                  "    pm.expect(pm.response.headers.has('x-ms-request-id')).to.be.true;",
                  "    ",
                  "    console.log('✅ Azure Functions headers validated');",
                  "});",
                  "",
                  "// Store metrics for reporting",
                  "pm.globals.set('azure_cold_start_time', pm.response.responseTime);"
                ]
              }
            }
          ],
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{azure_function_url}}/api/health",
              "host": ["{{azure_function_url}}"],
              "path": ["api", "health"]
            }
          }
        },
        {
          "name": "Health Check - Warm Start",
          "event": [
            {
              "listen": "prerequest",
              "script": {
                "exec": [
                  "// Wait 1 second then test warm start",
                  "setTimeout(function(){}, 1000);"
                ]
              }
            },
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AZURE FUNCTIONS VALIDATION: Warm Start",
                  "console.log('🔥 Azure Functions Health Check - Warm Start Test');",
                  "",
                  "pm.test('Status code is 200 OK', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Warm start response time optimal', function () {",
                  "    // Warm start should be much faster (< 2 seconds)",
                  "    pm.expect(pm.response.responseTime).to.be.below(2000);",
                  "    console.log(`🔥 Warm start time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('Performance improvement from cold start', function () {",
                  "    const coldStartTime = pm.globals.get('azure_cold_start_time');",
                  "    const warmStartTime = pm.response.responseTime;",
                  "    ",
                  "    pm.expect(warmStartTime).to.be.below(coldStartTime);",
                  "    ",
                  "    const improvement = ((coldStartTime - warmStartTime) / coldStartTime * 100).toFixed(2);",
                  "    console.log(`📈 Performance improvement: ${improvement}%`);",
                  "});",
                  "",
                  "// Store warm start metrics",
                  "pm.globals.set('azure_warm_start_time', pm.response.responseTime);"
                ]
              }
            }
          ],
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{azure_function_url}}/api/health",
              "host": ["{{azure_function_url}}"],
              "path": ["api", "health"]
            }
          }
        }
      ]
    },
    {
      "name": "Azure Function CRUD Operations",
      "item": [
        {
          "name": "Create User - Azure Function",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AZURE FUNCTIONS VALIDATION: Create User",
                  "console.log('➕ Azure Functions - Create User API Test');",
                  "",
                  "pm.test('Status code is 201 Created', function () {",
                  "    pm.response.to.have.status(201);",
                  "});",
                  "",
                  "pm.test('Response time under 5 seconds', function () {",
                  "    pm.expect(pm.response.responseTime).to.be.below(5000);",
                  "    console.log(`⏱️ Create user response time: ${pm.response.responseTime}ms`);",
                  "});",
                  "",
                  "pm.test('Azure Function execution context present', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson).to.have.property('azureContext');",
                  "    pm.expect(responseJson.azureContext).to.have.property('functionName');",
                  "    pm.expect(responseJson.azureContext).to.have.property('invocationId');",
                  "    pm.expect(responseJson.azureContext).to.have.property('subscriptionId');",
                  "    ",
                  "    console.log(`🔧 Function: ${responseJson.azureContext.functionName}`);",
                  "    console.log(`📋 Invocation: ${responseJson.azureContext.invocationId}`);",
                  "});",
                  "",
                  "pm.test('User data validation', function () {",
                  "    const responseJson = pm.response.json();",
                  "    pm.expect(responseJson.user).to.have.property('id');",
                  "    pm.expect(responseJson.user).to.have.property('name');",
                  "    pm.expect(responseJson.user).to.have.property('email');",
                  "    pm.expect(responseJson.user).to.have.property('createdAt');",
                  "    ",
                  "    // Store user ID for subsequent tests",
                  "    pm.globals.set('azure_user_id', responseJson.user.id);",
                  "});",
                  "",
                  "pm.test('Azure Application Insights correlation', function () {",
                  "    const responseJson = pm.response.json();",
                  "    if (responseJson.correlationId) {",
                  "        pm.expect(responseJson.correlationId).to.be.a('string');",
                  "        console.log(`📊 Correlation ID: ${responseJson.correlationId}`);",
                  "    }",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              },
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"name\": \"{{azure_test_user_name}}\",\n  \"email\": \"{{azure_test_user_email}}\",\n  \"department\": \"Engineering\"\n}"
            },
            "url": {
              "raw": "{{azure_function_url}}/api/users",
              "host": ["{{azure_function_url}}"],
              "path": ["api", "users"]
            }
          }
        }
      ]
    },
    {
      "name": "Azure Function Security",
      "item": [
        {
          "name": "Test Function Key Authentication",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AZURE FUNCTIONS VALIDATION: Function Key Auth",
                  "console.log('🔐 Azure Functions - Function Key Authentication Test');",
                  "",
                  "pm.test('Function key authentication successful', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Function key header validated', function () {",
                  "    // Check that request was properly authenticated",
                  "    const functionKeyHeader = pm.request.headers.get('x-functions-key');",
                  "    pm.expect(functionKeyHeader).to.not.be.empty;",
                  "    ",
                  "    console.log('✅ Function key authentication used');",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{azure_function_url}}/api/secure/profile",
              "host": ["{{azure_function_url}}"],
              "path": ["api", "secure", "profile"]
            }
          }
        },
        {
          "name": "Test Without Function Key",
          "event": [
            {
              "listen": "test",
              "script": {
                "exec": [
                  "// ☁️ AZURE FUNCTIONS VALIDATION: Authentication Required",
                  "console.log('🚫 Azure Functions - No Function Key Test');",
                  "",
                  "pm.test('Function key required', function () {",
                  "    pm.expect(pm.response.code).to.be.oneOf([401, 403]);",
                  "});",
                  "",
                  "pm.test('Proper error message', function () {",
                  "    const responseText = pm.response.text();",
                  "    pm.expect(responseText).to.include('Unauthorized');",
                  "    ",
                  "    console.log('✅ Proper function key error handling');",
                  "});"
                ]
              }
            }
          ],
          "request": {
            "auth": {
              "type": "noauth"
            },
            "method": "GET",
            "header": [
              {
                "key": "Accept",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{azure_function_url}}/api/secure/profile",
              "host": ["{{azure_function_url}}"],
              "path": ["api", "secure", "profile"]
            }
          }
        }
      ]
    }
  ]
}
```

### 2. Azure Functions Environment Configuration

#### Environment: `azure-functions-environment.postman_environment.json`

```json
{
  "id": "azure-functions-env-id",
  "name": "Azure Functions API Environment",
  "values": [
    {
      "key": "azure_function_url",
      "value": "https://your-function-app.azurewebsites.net",
      "description": "Azure Function App URL",
      "enabled": true
    },
    {
      "key": "azure_function_key",
      "value": "",
      "description": "Azure Function key for authentication (use secrets)",
      "enabled": true
    },
    {
      "key": "azure_subscription_id",
      "value": "",
      "description": "Azure subscription ID",
      "enabled": true
    },
    {
      "key": "azure_resource_group",
      "value": "api-functions-rg",
      "description": "Azure resource group name",
      "enabled": true
    },
    {
      "key": "azure_function_app_name",
      "value": "your-function-app",
      "description": "Azure Function App name",
      "enabled": true
    },
    {
      "key": "azure_test_user_name",
      "value": "Azure Test User",
      "description": "Test user name for Azure Functions testing",
      "enabled": true
    },
    {
      "key": "azure_test_user_email",
      "value": "azure.test@example.com",
      "description": "Test user email for Azure Functions testing",
      "enabled": true
    }
  ]
}
```

### 3. Azure Functions CI/CD Integration

#### Azure DevOps Pipeline: `azure-pipelines-functions-test.yml`

```yaml
trigger:
  branches:
    include:
      - main
      - develop

variables:
  azureSubscription: 'Azure-Service-Connection'
  functionAppName: 'your-function-app'
  resourceGroupName: 'api-functions-rg'

stages:
- stage: FunctionDeploymentCheck
  displayName: 'Verify Azure Function Deployment'
  jobs:
  - job: CheckDeployment
    displayName: 'Check Function App Status'
    pool:
      vmImage: 'ubuntu-latest'
    
    steps:
    - task: AzureCLI@2
      displayName: 'Verify Function App exists'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        inlineScript: |
          # Check if Function App exists
          az functionapp show --name $(functionAppName) --resource-group $(resourceGroupName)
          echo "✅ Function App $(functionAppName) exists"
          
    - task: AzureCLI@2
      displayName: 'Get Function App details'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        inlineScript: |
          # Get Function App details
          FUNCTION_INFO=$(az functionapp show --name $(functionAppName) --resource-group $(resourceGroupName))
          
          HOST_URL=$(echo $FUNCTION_INFO | jq -r '.defaultHostName')
          STATE=$(echo $FUNCTION_INFO | jq -r '.state')
          SKU=$(echo $FUNCTION_INFO | jq -r '.sku')
          
          echo "##vso[task.setvariable variable=functionHostUrl;isOutput=true]https://$HOST_URL"
          echo "##vso[task.setvariable variable=functionState;isOutput=true]$STATE"
          
          echo "📋 Function App Details:"
          echo "  Host URL: https://$HOST_URL"
          echo "  State: $STATE"
          echo "  SKU: $SKU"
          
    - task: AzureCLI@2
      displayName: 'Get Function keys'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        inlineScript: |
          # Get Function App master key
          MASTER_KEY=$(az functionapp keys list --name $(functionAppName) --resource-group $(resourceGroupName) --query masterKey -o tsv)
          echo "##vso[task.setvariable variable=functionMasterKey;isSecret=true]$MASTER_KEY"
          echo "✅ Function keys retrieved"

- stage: FunctionAPITesting
  displayName: 'Azure Functions API Testing'
  dependsOn: FunctionDeploymentCheck
  variables:
    functionUrl: $[ stageDependencies.FunctionDeploymentCheck.CheckDeployment.outputs['functionHostUrl'] ]
    functionKey: $[ stageDependencies.FunctionDeploymentCheck.CheckDeployment.outputs['functionMasterKey'] ]
  jobs:
  - job: RunAPITests
    displayName: 'Run Azure Functions API Tests'
    pool:
      vmImage: 'ubuntu-latest'
    
    steps:
    - task: NodeTool@0
      displayName: 'Install Node.js'
      inputs:
        versionSpec: '18.x'
        
    - script: |
        npm install -g newman newman-reporter-htmlextra
      displayName: 'Install Newman'
      
    - script: |
        # Create temporary environment file for Azure Functions
        cat > temp-azure-env.json << EOF
        {
          "id": "temp-azure-env",
          "name": "Temporary Azure Environment",
          "values": [
            {
              "key": "azure_function_url",
              "value": "$(functionUrl)",
              "enabled": true
            },
            {
              "key": "azure_function_key",
              "value": "$(functionKey)",
              "enabled": true
            },
            {
              "key": "azure_function_app_name",
              "value": "$(functionAppName)",
              "enabled": true
            },
            {
              "key": "azure_resource_group",
              "value": "$(resourceGroupName)",
              "enabled": true
            }
          ]
        }
        EOF
      displayName: 'Create Azure environment configuration'
      
    - script: |
        newman run azure-functions-api-validation.postman_collection.json \
          -e temp-azure-env.json \
          --reporters cli,htmlextra,json \
          --reporter-htmlextra-export $(Agent.TempDirectory)/azure-functions-test-results.html \
          --reporter-json-export $(Agent.TempDirectory)/azure-functions-test-results.json \
          --timeout 30000 \
          --verbose
      displayName: 'Run Azure Functions API Tests'
      
    - script: |
        # Parse test results
        if [ -f "$(Agent.TempDirectory)/azure-functions-test-results.json" ]; then
          TOTAL_TESTS=$(jq '.run.stats.tests.total' $(Agent.TempDirectory)/azure-functions-test-results.json)
          FAILED_TESTS=$(jq '.run.stats.tests.failed' $(Agent.TempDirectory)/azure-functions-test-results.json)
          
          echo "##vso[task.setvariable variable=totalTests]$TOTAL_TESTS"
          echo "##vso[task.setvariable variable=failedTests]$FAILED_TESTS"
          
          echo "📊 Azure Functions Test Results:"
          echo "  Total: $TOTAL_TESTS"
          echo "  Failed: $FAILED_TESTS"
        fi
      displayName: 'Parse test results'
      
    - script: |
        rm -f temp-azure-env.json
      displayName: 'Cleanup sensitive files'
      
    - task: PublishHtmlReport@1
      displayName: 'Publish Azure Functions Test Report'
      inputs:
        reportDir: '$(Agent.TempDirectory)'
        tabName: 'Azure Functions Tests'

- stage: FunctionMonitoring
  displayName: 'Azure Function Performance Monitoring'
  dependsOn: FunctionAPITesting
  jobs:
  - job: MonitorPerformance
    displayName: 'Monitor Function Performance'
    pool:
      vmImage: 'ubuntu-latest'
    
    steps:
    - task: AzureCLI@2
      displayName: 'Get Function App metrics'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        inlineScript: |
          # Get Function App metrics from Azure Monitor
          END_TIME=$(date -u +%Y-%m-%dT%H:%M:%S)
          START_TIME=$(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S)
          
          echo "📊 Azure Function Performance Metrics (Last Hour):"
          
          # Function execution count
          EXECUTION_COUNT=$(az monitor metrics list \
            --resource "/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$(resourceGroupName)/providers/Microsoft.Web/sites/$(functionAppName)" \
            --metric "FunctionExecutionCount" \
            --start-time $START_TIME \
            --end-time $END_TIME \
            --aggregation Total \
            --query 'value[0].timeseries[0].data[-1].total' -o tsv 2>/dev/null || echo "0")
          
          # Function execution units
          EXECUTION_UNITS=$(az monitor metrics list \
            --resource "/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$(resourceGroupName)/providers/Microsoft.Web/sites/$(functionAppName)" \
            --metric "FunctionExecutionUnits" \
            --start-time $START_TIME \
            --end-time $END_TIME \
            --aggregation Total \
            --query 'value[0].timeseries[0].data[-1].total' -o tsv 2>/dev/null || echo "0")
          
          echo "  Function Executions: ${EXECUTION_COUNT:-0}"
          echo "  Execution Units: ${EXECUTION_UNITS:-0}"
          
          if [ "${EXECUTION_COUNT:-0}" -gt 0 ]; then
            echo "✅ Function App is actively processing requests"
          else
            echo "⚠️ No recent executions detected"
          fi
```

This comprehensive cloud function validation guide provides complete testing strategies for both AWS Lambda and Azure Functions, including deployment verification, performance monitoring, security testing, and CI/CD integration across multiple platforms.