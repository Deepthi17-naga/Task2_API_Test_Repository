@echo off
echo ============================================
echo  Quick Test - Reqres API User Retrieval
echo ============================================
echo.

echo [INFO] Testing GET request with valid user IDs...
echo [INFO] Reqres API has predefined users with IDs 1-12
echo.

REM Test with a few different user IDs to verify they work
echo [TEST 1] Testing with User ID 1:
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --folder "User Management" --global-var "current_user_id=1" --reporters cli

echo.
echo [TEST 2] Testing with User ID 2:
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --folder "User Management" --global-var "current_user_id=2" --reporters cli

echo.
echo [TEST 3] Testing complete workflow with random valid IDs:
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --folder "User Management" --reporters cli

echo.
echo [INFO] Testing completed. Check above output for any remaining 404 errors.
pause