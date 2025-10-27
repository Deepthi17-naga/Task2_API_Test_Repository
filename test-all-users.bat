@echo off
echo ============================================
echo  Test ALL User IDs (1-12) - GET Requests
echo ============================================
echo.

REM Create necessary directories
if not exist "reports" mkdir reports
if not exist "logs" mkdir logs

echo [INFO] Testing GET requests for ALL user IDs (1-12)
echo [INFO] Target API: https://reqres.in/api/users/{id}
echo [INFO] This will test each user ID individually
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

REM Set timestamp for reports
for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
set "timestamp=%dt:~0,4%-%dt:~4,2%-%dt:~6,2%_%dt:~8,2%-%dt:~10,2%-%dt:~12,2%"

echo [INFO] Method 1: Using iterations to test all user IDs automatically
echo [INFO] Running 12 iterations to cover all user IDs...
echo.

newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --folder "User Management" ^
  -n 12 ^
  --reporters cli,html,json ^
  --reporter-html-export reports/all-users-test-%timestamp%.html ^
  --reporter-json-export reports/all-users-test-%timestamp%.json ^
  --timeout 10000 ^
  --verbose

if %errorlevel% eql 0 (
    echo.
    echo [SUCCESS] All user IDs (1-12) tested successfully!
) else (
    echo.
    echo [WARNING] Some tests may have failed. Check the detailed report.
)

echo.
echo [INFO] Method 2: Using data file to test all user IDs explicitly
echo [INFO] Running with external data file for user IDs...
echo.

newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --folder "User Management" ^
  -d all-user-ids.json ^
  --reporters cli,html ^
  --reporter-html-export reports/data-driven-users-%timestamp%.html ^
  --timeout 10000

echo.
echo ============================================
echo  Testing Summary
echo ============================================
echo [INFO] Reports generated:
echo   - All Users Test: reports/all-users-test-%timestamp%.html
echo   - Data Driven Test: reports/data-driven-users-%timestamp%.html
echo   - JSON Results: reports/all-users-test-%timestamp%.json
echo.
echo [INFO] Opening detailed report...
start reports/all-users-test-%timestamp%.html

echo.
echo [INFO] Test completed! Check reports for detailed results.
echo [INFO] Each user ID (1-12) should have been tested individually.
pause