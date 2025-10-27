# Quick Setup and Execution Guide

## 🚀 Quick Start (Windows)

1. **Open PowerShell as Administrator**

2. **Install Node.js and Newman:**
   ```powershell
   # Install Node.js (if not already installed)
   # Download from: https://nodejs.org/

   # Install Newman globally
   npm install -g newman newman-reporter-html
   ```

3. **Navigate to project directory:**
   ```powershell
   cd "c:\PROJECTS-Automation\API_Postman"
   ```

4. **Run the test suite:**
   ```powershell
   .\run-tests.bat
   ```

## 📋 Manual Execution Commands

### Basic Test Execution
```powershell
# Simple test run
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json

# With HTML report
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --reporters cli,html --reporter-html-export reports/test-report.html

# With JSON report for CI/CD
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --reporters cli,json --reporter-json-export reports/test-results.json
```

### Advanced Options
```powershell
# Verbose output with detailed logs
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --verbose

# Run specific folder only
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --folder "User Management"

# Multiple iterations
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json -n 3

# With delay between requests
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --delay-request 1000

# Data-driven testing
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json -d test-data.json
```

## 📊 Expected Output

### Successful Test Run
```
┌─────────────────────────┬──────────────────┬──────────────────┐
│                         │         executed │           failed │
├─────────────────────────┼──────────────────┼──────────────────┤
│              iterations │                1 │                0 │
├─────────────────────────┼──────────────────┼──────────────────┤
│                requests │                6 │                0 │
├─────────────────────────┼──────────────────┼──────────────────┤
│            test-scripts │               12 │                0 │
├─────────────────────────┼──────────────────┼──────────────────┤
│      prerequest-scripts │                8 │                0 │
├─────────────────────────┼──────────────────┼──────────────────┤
│              assertions │               28 │                0 │
├─────────────────────────┴──────────────────┴──────────────────┤
│ total run duration: 2.1s                                      │
├────────────────────────────────────────────────────────────────┤
│ total data received: 1.2KB (approx)                           │
├────────────────────────────────────────────────────────────────┤
│ average response time: 156ms [min: 98ms, max: 234ms, s.d.: 42ms] │
└────────────────────────────────────────────────────────────────┘
```

### Test Assertions Checked
✅ Status code is 201 Created  
✅ Response time is less than 2000ms  
✅ Response has required fields  
✅ Response body contains correct user data  
✅ User ID is a valid number  
✅ Created timestamp is valid  
✅ Status code is 200 OK  
✅ User data contains required fields  
✅ User ID matches requested ID  
✅ Email format is valid  
✅ Avatar URL is valid  
✅ Updated data matches request  
✅ Status code is 204 No Content  
✅ Response body is empty  

## 🔧 Troubleshooting

### Issue: Newman not found
```powershell
# Solution: Install Newman globally
npm install -g newman newman-reporter-html
```

### Issue: Permission denied
```powershell
# Solution: Run PowerShell as Administrator
# Or set execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Issue: Reports not generating
```powershell
# Solution: Create reports directory
mkdir reports
mkdir logs
```

### Issue: Network timeout
```powershell
# Solution: Increase timeout
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --timeout 15000
```

## 📁 Generated Files

After successful execution, you'll find:
- `reports/reqres-test-report-[timestamp].html` - Visual test report
- `reports/reqres-test-results-[timestamp].json` - Machine-readable results
- Console logs with detailed execution information

## 🎯 Next Steps

1. **Import into Postman**: Import both collection and environment files into Postman GUI
2. **Customize Tests**: Modify assertions or add new test cases
3. **CI/CD Integration**: Use the Newman commands in your pipeline
4. **Schedule Tests**: Set up automated test execution
5. **Monitor Results**: Regular analysis of test reports