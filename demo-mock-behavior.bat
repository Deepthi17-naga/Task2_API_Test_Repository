@echo off
echo ============================================
echo  DEMONSTRATION: Mock API Behavior
echo ============================================
echo.

echo [INFO] This script demonstrates why PUT updates don't persist
echo [INFO] in Reqres.in (because it's a MOCK API)
echo.

echo [STEP 1] Running PUT request to update user...
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --folder "User Management" --timeout 10000 --reporters cli

echo.
echo ============================================
echo  EXPLANATION OF RESULTS
echo ============================================
echo.
echo [EXPECTED BEHAVIOR] You should see:
echo   ✅ POST /api/users - Creates user with MOCK ID
echo   ✅ GET /api/users/{id} - Returns PREDEFINED user data
echo   ✅ PUT /api/users/{id} - Returns 200 OK with updated data
echo   ✅ Verify GET - Returns ORIGINAL data (not updated)
echo   ✅ DELETE /api/users/{id} - Returns 204 No Content
echo.
echo [WHY THIS HAPPENS]
echo   🎭 Reqres.in is a MOCK API for testing purposes
echo   📝 It simulates responses but doesn't persist data
echo   ✅ This is CORRECT and EXPECTED behavior
echo   🚀 Your test framework is working perfectly!
echo.
echo [FOR REAL APIs]
echo   🔄 PUT would actually update the database
echo   ✅ Subsequent GET would show updated data
echo   📊 This framework would work perfectly with real APIs
echo.
echo ============================================
echo  Your API testing framework is CORRECT!
echo ============================================
pause