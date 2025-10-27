@echo off
echo ============================================
echo  DEDICATED TEST: All User IDs (1-12)
echo ============================================
echo.

if not exist "reports" mkdir reports

REM Set timestamp for reports
for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
set "timestamp=%dt:~0,4%-%dt:~4,2%-%dt:~6,2%_%dt:~8,2%-%dt:~10,2%-%dt:~12,2%"

echo [INFO] Testing ALL User IDs with dedicated collection
echo [INFO] This will test each user ID (1-12) individually
echo.

newman run test-all-user-ids.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  -d all-user-ids.json ^
  --reporters cli,html,json ^
  --reporter-html-export reports/complete-user-test-%timestamp%.html ^
  --reporter-json-export reports/complete-user-test-%timestamp%.json ^
  --timeout 10000 ^
  --verbose

echo.
echo ============================================
echo  Individual User ID Testing Summary
echo ============================================
echo [INFO] Report: reports/complete-user-test-%timestamp%.html
echo [INFO] JSON Results: reports/complete-user-test-%timestamp%.json
echo.

if %errorlevel% eql 0 (
    echo [SUCCESS] ✅ All 12 user IDs tested successfully!
    echo [INFO] Each user ID (1-12) was validated individually
) else (
    echo [WARNING] ⚠️  Some user ID tests may have failed
    echo [INFO] Check the detailed report for specific failures
)

echo.
echo [INFO] Opening detailed test report...
start reports/complete-user-test-%timestamp%.html

pause