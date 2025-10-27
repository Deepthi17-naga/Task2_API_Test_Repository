# 🎭 Reqres.in Mock API Automation Framework

A comprehensive API testing framework demonstrating professional testing capabilities with the **Reqres.in mock API**. This framework showcases advanced testing strategies while intelligently handling mock API limitations.

## 📋 Overview

This framework provides automated testing for the Reqres.in mock API endpoints with comprehensive assertions for:
- ✅ Status codes validation
- ✅ Response body validation  
- ✅ Response time verification (< 2s)
- ✅ JSON schema validation
- ✅ Error handling scenarios
- ⚠️ **Mock API Behavior Understanding**: Intelligent handling of simulated data persistence

## 🎯 **Important: Mock API Nature**

**Critical Understanding**: Reqres.in is a **mock API service** that simulates real API behavior:

```
🎭 MOCK API CHARACTERISTICS:
├── 📊 Data Persistence: NO - Changes are simulated only
├── 👥 User Database: Fixed (Users 1-12 predefined)
├── 🔄 CRUD Operations: Returns proper responses but doesn't persist data
├── ⚠️ POST /api/users: Returns fake IDs that don't actually exist
├── ⚠️ PUT/DELETE: Simulates success but data remains unchanged
└── ✅ GET /api/users/{id}: Only works with IDs 1-12
```

**Our Framework's Intelligent Solutions:**
- ✅ **Contract Testing Focus**: Validates API responses and structure instead of data persistence
- ✅ **Educational Documentation**: Clear understanding of mock vs real API behavior
- ✅ **Workaround Strategies**: Uses valid user IDs (1-12) instead of fake POST responses
- ✅ **Production Guidance**: Instructions for adapting to real APIs

## 🚀 Framework Features

### Core Testing Capabilities
- **Complete CRUD Operations**: POST, GET, PUT, DELETE for user management
- **Mock API Intelligence**: Handles Reqres.in specific behaviors and limitations
- **Dynamic Test Data**: Automated test data generation and management
- **Comprehensive Assertions**: Status codes, response times, schema validation
- **Environment Management**: Configurable base URLs and test variables
- **Advanced Reporting**: HTML, JSON, and detailed test execution reports

### Mock API Adaptations
- **Valid User ID Testing**: Systematic testing of all predefined users (1-12)
- **Contract Testing**: Focus on API interface validation vs data persistence
- **Educational Documentation**: Clear explanations of mock API behavior
- **Real-World Guidance**: Instructions for production API testing
- **Error Scenario Testing**: Comprehensive negative test case coverage

### Enterprise Features
- **CI/CD Integration**: Full pipeline support (GitHub Actions, Jenkins, Azure DevOps, GitLab)
- **Docker Containerization**: Multi-stage builds with production-ready configurations
- **Cross-Platform Support**: Windows, Linux, macOS compatibility
- **Local CI/CD Simulation**: Scripts for testing pipelines locally
- **Schema Validation**: Complete JSON schema validation for all endpoints

## 📁 Project Structure

```
API_Postman/
├── reqres-api-automation.postman_collection.json   # Main test collection
├── reqres-environment.postman_environment.json     # Environment configuration
├── test-data.json                                   # Test data for data-driven tests
├── package.json                                     # Node.js dependencies
├── newman-config.json                              # Newman configuration options
├── run-tests.bat                                    # Windows test execution script
├── run-tests.sh                                     # Linux/Mac test execution script
├── reports/                                         # Generated test reports
└── logs/                                           # Execution logs
```

## 🛠️ Setup Instructions

### Prerequisites
- Node.js (v14 or higher)
- npm (Node Package Manager)

### Installation

1. **Clone or download the project files**

2. **Install Newman globally:**
   ```bash
   npm install -g newman newman-reporter-html
   ```

3. **Create necessary directories:**
   ```bash
   mkdir reports logs
   ```

4. **Install project dependencies (optional):**
   ```bash
   npm install
   ```

## 🧪 Test Execution

### Quick Start

**Windows:**
```cmd
run-tests.bat
```

**Linux/Mac:**
```bash
chmod +x run-tests.sh
./run-tests.sh
```

### Manual Execution

**Basic test run:**
```bash
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json
```

**With detailed HTML report:**
```bash
newman run reqres-api-automation.postman_collection.json \
  -e reqres-environment.postman_environment.json \
  --reporters cli,html \
  --reporter-html-export reports/test-report.html
```

**Verbose output:**
```bash
newman run reqres-api-automation.postman_collection.json \
  -e reqres-environment.postman_environment.json \
  --verbose
```

### NPM Scripts

```bash
# Run basic tests
npm run test

# Run tests with verbose output
npm run test-verbose

# Run only User Management tests
npm run test-user-management

# Run only negative test cases
npm run test-negative

# Run with external test data
npm run test-with-data

# Run multiple iterations
npm run test-iterations
```

## 📊 Test Coverage

### Endpoints Tested

| Method | Endpoint | Description | Assertions |
|--------|----------|-------------|------------|
| POST | `/api/users` | Create new user | Status 201, response structure, data validation, response time |
| GET | `/api/users/{id}` | Get user by ID | Status 200, user data fields, email format, response time |
| PUT | `/api/users/{id}` | Update user | Status 200, updated data validation, timestamp check |
| DELETE | `/api/users/{id}` | Delete user | Status 204, empty response body, response time |
| GET | `/api/users/999999` | Non-existent user | Status 404, error handling |

### Assertion Categories

1. **Status Code Validation**
   - Correct HTTP status codes for each operation
   - Error status codes for invalid requests

2. **Response Body Validation**
   - Required fields presence
   - Data type validation
   - Content validation against request data

3. **Response Time Validation**
   - All requests must complete under 2000ms
   - Global timeout checks under 5000ms

4. **Data Integrity**
   - Dynamic variable management between requests
   - User ID consistency across operations
   - Timestamp validation for create/update operations

## 🔧 Configuration

### Environment Variables

The framework uses the following environment variables:

- `base_url`: API base URL (default: https://reqres.in)
- `api_timeout`: Maximum response time (default: 2000ms)
- Dynamic variables for test data management
- User IDs for CRUD operation chaining

### Customization

1. **Modify Base URL**: Update the `base_url` in the environment file
2. **Adjust Timeouts**: Change `api_timeout` value
3. **Add Test Data**: Modify `test-data.json` for data-driven tests
4. **Extend Tests**: Add new requests to the collection

## 📈 Reporting

The framework generates multiple report formats:

### HTML Reports
- Comprehensive visual reports with test results
- Request/response details
- Execution timeline
- Pass/fail statistics

### JSON Reports
- Machine-readable test results
- Integration with CI/CD pipelines
- Detailed assertion results

### Console Output
- Real-time test execution feedback
- Detailed logs with request/response data
- Error messages and stack traces

## 🔍 Monitoring & Logging

### Console Logging
The framework includes comprehensive logging:
- Pre-request data generation
- Request execution details
- Response validation results
- Test completion summaries

### Report Analysis
- Response time trends
- Success/failure rates
- Data validation results
- Error patterns

## 🚀 CI/CD Integration

### GitHub Actions Example
```yaml
name: API Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-node@v2
        with:
          node-version: '16'
      - run: npm install -g newman
      - run: newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --reporters cli,json --reporter-json-export results.json
```

### Jenkins Integration
```groovy
pipeline {
    agent any
    stages {
        stage('API Tests') {
            steps {
                sh 'newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --reporters cli,html --reporter-html-export reports/test-report.html'
            }
            post {
                always {
                    publishHTML([
                        allowMissing: false,
                        alwaysLinkToLastBuild: true,
                        keepAll: true,
                        reportDir: 'reports',
                        reportFiles: 'test-report.html',
                        reportName: 'API Test Report'
                    ])
                }
            }
        }
    }
}
```

## 🛡️ Best Practices

1. **Environment Management**: Use separate environments for different testing stages
2. **Data Isolation**: Use dynamic data generation to avoid test interference
3. **Response Time Monitoring**: Regular monitoring of API performance
4. **Error Handling**: Comprehensive negative testing scenarios
5. **Reporting**: Regular analysis of test reports for trends and issues

## 🐛 Troubleshooting

### Common Issues

1. **Newman not found**: Install Newman globally using `npm install -g newman`
2. **Permission errors**: Ensure proper file permissions for scripts
3. **Network timeouts**: Check internet connectivity and API availability
4. **Report generation fails**: Verify write permissions for reports directory

### Debug Mode
Run tests with verbose output for detailed debugging:
```bash
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --verbose
```

## 📞 Support

For issues and questions:
1. Check the troubleshooting section
2. Review Newman documentation
3. Validate collection and environment files
4. Check network connectivity to reqres.in

## 📄 License

This project is licensed under the MIT License - see the package.json for details.