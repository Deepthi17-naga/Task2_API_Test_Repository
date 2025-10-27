@echo off
echo ============================================
echo  LOCAL CI/CD SIMULATION
echo ============================================
echo.

echo [INFO] Simulating CI/CD pipeline execution locally
echo [INFO] This script mimics the CI/CD workflow for testing
echo.

REM Set environment variables
set TEST_ENVIRONMENT=local
set TEST_SUITE=all
set BUILD_NUMBER=local-%DATE:~-4,4%%DATE:~-10,2%%DATE:~-7,2%-%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%
set BUILD_NUMBER=%BUILD_NUMBER: =0%

echo [ENVIRONMENT] 
echo   TEST_ENVIRONMENT: %TEST_ENVIRONMENT%
echo   TEST_SUITE: %TEST_SUITE%
echo   BUILD_NUMBER: %BUILD_NUMBER%
echo.

REM Create necessary directories
if not exist "reports" mkdir reports
if not exist "logs" mkdir logs
if not exist "artifacts" mkdir artifacts

echo [STEP 1/6] Validating environment...
echo.

REM Check if Newman is installed
newman --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Newman is not installed. Installing Newman...
    npm install -g newman newman-reporter-html newman-reporter-htmlextra newman-reporter-json-summary
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install Newman. Please install manually.
        pause
        exit /b 1
    )
)

echo [SUCCESS] Newman is available
newman --version

echo.
echo [STEP 2/6] Validating test files...
echo.

if not exist "reqres-api-automation.postman_collection.json" (
    echo [ERROR] Main collection file not found!
    pause
    exit /b 1
)

if not exist "reqres-environment.postman_environment.json" (
    echo [ERROR] Environment file not found!
    pause
    exit /b 1
)

if not exist "test-all-user-ids.postman_collection.json" (
    echo [ERROR] User IDs collection file not found!
    pause
    exit /b 1
)

if not exist "all-user-ids.json" (
    echo [ERROR] Test data file not found!
    pause
    exit /b 1
)

echo [SUCCESS] All required test files validated

echo.
echo [STEP 3/6] Running parallel test suites...
echo.

REM Run User Management Tests
echo [TEST SUITE 1/4] User Management CRUD Tests
newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --folder "User Management" ^
  --reporters cli,html,htmlextra,json,json-summary ^
  --reporter-html-export reports/user-management-report-%BUILD_NUMBER%.html ^
  --reporter-htmlextra-export reports/user-management-detailed-%BUILD_NUMBER%.html ^
  --reporter-json-export reports/user-management-results-%BUILD_NUMBER%.json ^
  --reporter-json-summary-export reports/user-management-summary-%BUILD_NUMBER%.json ^
  --timeout 15000 ^
  --verbose

if %errorlevel% neq 0 (
    echo [WARNING] User Management tests had failures
    set USER_MANAGEMENT_FAILED=true
) else (
    echo [SUCCESS] User Management tests passed
)

echo.
echo [TEST SUITE 2/4] All User IDs Tests
newman run test-all-user-ids.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  -d all-user-ids.json ^
  --reporters cli,html,htmlextra,json,json-summary ^
  --reporter-html-export reports/all-user-ids-report-%BUILD_NUMBER%.html ^
  --reporter-htmlextra-export reports/all-user-ids-detailed-%BUILD_NUMBER%.html ^
  --reporter-json-export reports/all-user-ids-results-%BUILD_NUMBER%.json ^
  --reporter-json-summary-export reports/all-user-ids-summary-%BUILD_NUMBER%.json ^
  --timeout 15000 ^
  --verbose

if %errorlevel% neq 0 (
    echo [WARNING] All User IDs tests had failures
    set ALL_USER_IDS_FAILED=true
) else (
    echo [SUCCESS] All User IDs tests passed
)

echo.
echo [TEST SUITE 3/4] Negative Test Cases
newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --folder "Negative Test Cases" ^
  --reporters cli,html,htmlextra,json,json-summary ^
  --reporter-html-export reports/negative-tests-report-%BUILD_NUMBER%.html ^
  --reporter-htmlextra-export reports/negative-tests-detailed-%BUILD_NUMBER%.html ^
  --reporter-json-export reports/negative-tests-results-%BUILD_NUMBER%.json ^
  --reporter-json-summary-export reports/negative-tests-summary-%BUILD_NUMBER%.json ^
  --timeout 15000 ^
  --verbose

if %errorlevel% neq 0 (
    echo [WARNING] Negative tests had failures
    set NEGATIVE_TESTS_FAILED=true
) else (
    echo [SUCCESS] Negative tests passed
)

echo.
echo [TEST SUITE 4/4] Schema Validation Tests
newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --reporters cli,html,htmlextra,json,json-summary ^
  --reporter-html-export reports/schema-validation-report-%BUILD_NUMBER%.html ^
  --reporter-htmlextra-export reports/schema-validation-detailed-%BUILD_NUMBER%.html ^
  --reporter-json-export reports/schema-validation-results-%BUILD_NUMBER%.json ^
  --reporter-json-summary-export reports/schema-validation-summary-%BUILD_NUMBER%.json ^
  --timeout 15000 ^
  --verbose

if %errorlevel% neq 0 (
    echo [WARNING] Schema validation tests had failures
    set SCHEMA_VALIDATION_FAILED=true
) else (
    echo [SUCCESS] Schema validation tests passed
)

echo.
echo [STEP 4/6] Processing test results...
echo.

REM Generate CI/CD summary report
echo # 🤖 Local CI/CD Pipeline Summary > reports/pipeline-summary-%BUILD_NUMBER%.md
echo. >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo **Build Number:** %BUILD_NUMBER% >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo **Environment:** %TEST_ENVIRONMENT% >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo **Test Suite:** %TEST_SUITE% >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo **Execution Date:** %DATE% %TIME% >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo. >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo ## 📊 Test Suite Results >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo. >> reports/pipeline-summary-%BUILD_NUMBER%.md

if "%USER_MANAGEMENT_FAILED%"=="true" (
    echo - ❌ User Management Tests: FAILED >> reports/pipeline-summary-%BUILD_NUMBER%.md
) else (
    echo - ✅ User Management Tests: PASSED >> reports/pipeline-summary-%BUILD_NUMBER%.md
)

if "%ALL_USER_IDS_FAILED%"=="true" (
    echo - ❌ All User IDs Tests: FAILED >> reports/pipeline-summary-%BUILD_NUMBER%.md
) else (
    echo - ✅ All User IDs Tests: PASSED >> reports/pipeline-summary-%BUILD_NUMBER%.md
)

if "%NEGATIVE_TESTS_FAILED%"=="true" (
    echo - ❌ Negative Test Cases: FAILED >> reports/pipeline-summary-%BUILD_NUMBER%.md
) else (
    echo - ✅ Negative Test Cases: PASSED >> reports/pipeline-summary-%BUILD_NUMBER%.md
)

if "%SCHEMA_VALIDATION_FAILED%"=="true" (
    echo - ❌ Schema Validation Tests: FAILED >> reports/pipeline-summary-%BUILD_NUMBER%.md
) else (
    echo - ✅ Schema Validation Tests: PASSED >> reports/pipeline-summary-%BUILD_NUMBER%.md
)

echo. >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo ## 📁 Generated Artifacts >> reports/pipeline-summary-%BUILD_NUMBER%.md
echo. >> reports/pipeline-summary-%BUILD_NUMBER%.md

for %%f in (reports\*.html) do (
    echo - [%%~nxf](%%f) >> reports/pipeline-summary-%BUILD_NUMBER%.md
)

echo.
echo [STEP 5/6] Archiving artifacts...
echo.

REM Create artifacts archive directory
mkdir artifacts\%BUILD_NUMBER% 2>nul
copy reports\*.html artifacts\%BUILD_NUMBER%\ >nul 2>&1
copy reports\*.json artifacts\%BUILD_NUMBER%\ >nul 2>&1
copy reports\*.md artifacts\%BUILD_NUMBER%\ >nul 2>&1

echo [SUCCESS] Artifacts archived in: artifacts\%BUILD_NUMBER%\

echo.
echo [STEP 6/6] Pipeline completion...
echo.

REM Determine overall pipeline status
set PIPELINE_STATUS=SUCCESS
if "%USER_MANAGEMENT_FAILED%"=="true" set PIPELINE_STATUS=FAILED
if "%ALL_USER_IDS_FAILED%"=="true" set PIPELINE_STATUS=FAILED  
if "%NEGATIVE_TESTS_FAILED%"=="true" set PIPELINE_STATUS=FAILED
if "%SCHEMA_VALIDATION_FAILED%"=="true" set PIPELINE_STATUS=FAILED

echo ============================================
echo  🤖 CI/CD PIPELINE RESULTS
echo ============================================
echo.
echo [PIPELINE STATUS] %PIPELINE_STATUS%
echo [BUILD NUMBER] %BUILD_NUMBER%
echo [TOTAL DURATION] Pipeline completed
echo.
echo [TEST RESULTS SUMMARY]
if "%USER_MANAGEMENT_FAILED%"=="true" (
    echo   ❌ User Management Tests: FAILED
) else (
    echo   ✅ User Management Tests: PASSED
)
if "%ALL_USER_IDS_FAILED%"=="true" (
    echo   ❌ All User IDs Tests: FAILED
) else (
    echo   ✅ All User IDs Tests: PASSED  
)
if "%NEGATIVE_TESTS_FAILED%"=="true" (
    echo   ❌ Negative Test Cases: FAILED
) else (
    echo   ✅ Negative Test Cases: PASSED
)
if "%SCHEMA_VALIDATION_FAILED%"=="true" (
    echo   ❌ Schema Validation Tests: FAILED
) else (
    echo   ✅ Schema Validation Tests: PASSED
)
echo.
echo [ARTIFACTS GENERATED]
echo   📄 HTML Reports: reports\*-report-%BUILD_NUMBER%.html
echo   📊 JSON Results: reports\*-results-%BUILD_NUMBER%.json
echo   📋 Summary: reports\pipeline-summary-%BUILD_NUMBER%.md
echo   📁 Archive: artifacts\%BUILD_NUMBER%\
echo.
echo [NEXT STEPS]
echo   1. Review detailed HTML reports
echo   2. Check pipeline summary: reports\pipeline-summary-%BUILD_NUMBER%.md
echo   3. Archive artifacts for CI/CD integration
echo   4. Monitor test trends and performance
echo.

if "%PIPELINE_STATUS%"=="SUCCESS" (
    echo [INFO] 🎉 All tests passed! Pipeline completed successfully.
    echo [INFO] Opening main test report...
    start reports\schema-validation-report-%BUILD_NUMBER%.html
) else (
    echo [WARNING] ⚠️ Some tests failed. Review the reports for details.
    echo [INFO] Opening summary report...
    start reports\pipeline-summary-%BUILD_NUMBER%.md
)

echo.
echo ============================================
echo  Local CI/CD simulation completed!
echo ============================================
pause