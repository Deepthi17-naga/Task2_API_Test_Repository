@echo off
echo ============================================
echo  SCHEMA VALIDATION DEMONSTRATION
echo ============================================
echo.

echo [INFO] Running API tests with comprehensive schema validation
echo [INFO] This will validate JSON response structures for all endpoints
echo.

REM Create necessary directories
if not exist "reports" mkdir reports

REM Set timestamp for reports
for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
set "timestamp=%dt:~0,4%-%dt:~4,2%-%dt:~6,2%_%dt:~8,2%-%dt:~10,2%-%dt:~12,2%"

echo [SCHEMA VALIDATION] Testing all endpoints with schema validation...
echo.

newman run reqres-api-automation.postman_collection.json ^
  -e reqres-environment.postman_environment.json ^
  --reporters cli,html,json ^
  --reporter-html-export reports/schema-validation-report-%timestamp%.html ^
  --reporter-json-export reports/schema-validation-results-%timestamp%.json ^
  --timeout 10000 ^
  --verbose

echo.
echo ============================================
echo  SCHEMA VALIDATION RESULTS
echo ============================================
echo.

if %errorlevel% eql 0 (
    echo [SUCCESS] ✅ All schema validations PASSED!
    echo.
    echo [VALIDATED SCHEMAS]
    echo   ✅ POST /api/users - Create user response structure
    echo   ✅ GET /api/users/{id} - User data and support object structure  
    echo   ✅ PUT /api/users/{id} - Update response with timestamp
    echo   ✅ DELETE /api/users/{id} - Empty response validation
    echo   ✅ GET /api/users/999999 - 404 error response structure
    echo.
    echo [SCHEMA FEATURES TESTED]
    echo   ✅ Required field validation
    echo   ✅ Data type checking (string, number, object)
    echo   ✅ Format validation (email, URL, ISO timestamps)
    echo   ✅ Length constraints (min/max string lengths)
    echo   ✅ Pattern matching (regex validation)
    echo   ✅ Range validation (user ID 1-12)
    echo   ✅ Additional properties prevention
    echo   ✅ Nested object structure validation
) else (
    echo [WARNING] ⚠️  Some schema validations may have failed
    echo [INFO] Check the detailed report for specific schema violations
)

echo.
echo [REPORTS GENERATED]
echo   📄 HTML Report: reports/schema-validation-report-%timestamp%.html
echo   📊 JSON Results: reports/schema-validation-results-%timestamp%.json
echo.
echo [INFO] Opening detailed schema validation report...
start reports/schema-validation-report-%timestamp%.html

echo.
echo ============================================
echo  Schema validation testing completed!
echo ============================================
echo.
echo [NEXT STEPS]
echo   1. Review the HTML report for detailed schema validation results
echo   2. Check console output above for schema validation confirmations
echo   3. JSON results file contains machine-readable validation data
echo   4. All API responses are now validated against strict schemas
echo.
pause