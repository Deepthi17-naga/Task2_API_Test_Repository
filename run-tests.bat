@echo off
echo ============================================
echo  Reqres API Automation Test Suite
echo ============================================
echo.

REM Create necessary directories
if not exist "reports" mkdir reports
if not exist "logs" mkdir logs

echo [INFO] Starting API automation tests...
echo [INFO] Target API: https://reqres.in
echo [INFO] Test Collection: reqres-api-automation.postman_collection.json
echo [INFO] Environment: reqres-environment.postman_environment.json
echo.

REM Check if Newman is installed
newman --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Newman is not installed. Installing Newman...
    npm install -g newman newman-reporter-html
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install Newman. Please install manually.
        pause
        exit /b 1
    )
)

echo [INFO] Newman version:
newman --version
echo.

REM Set timestamp for reports
for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
set "timestamp=%dt:~0,4%-%dt:~4,2%-%dt:~6,2%_%dt:~8,2%-%dt:~10,2%-%dt:~12,2%"

echo [INFO] Running complete test suite...
echo [INFO] Generating reports with timestamp: %timestamp%
echo.

REM Run the complete test suite with detailed reporting
newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --reporters cli,html,json ^
  --reporter-html-export reports/reqres-test-report-%timestamp%.html ^
  --reporter-json-export reports/reqres-test-results-%timestamp%.json ^
  --timeout 10000 ^
  --verbose

if %errorlevel% eql 0 (
    echo.
    echo [SUCCESS] All tests completed successfully!
    echo [INFO] Reports generated:
    echo   - HTML Report: reports/reqres-test-report-%timestamp%.html
    echo   - JSON Report: reports/reqres-test-results-%timestamp%.json
) else (
    echo.
    echo [WARNING] Some tests may have failed. Check the reports for details.
    echo [INFO] Reports generated:
    echo   - HTML Report: reports/reqres-test-report-%timestamp%.html
    echo   - JSON Report: reports/reqres-test-results-%timestamp%.json
)

echo.
echo [INFO] Opening HTML report...
start reports/reqres-test-report-%timestamp%.html

echo.
echo ============================================
echo  Test execution completed
echo ============================================
pause