#!/bin/bash

# Reqres API Automation Test Suite - Linux/Mac Version

echo "============================================"
echo " Reqres API Automation Test Suite"
echo "============================================"
echo

# Create necessary directories
mkdir -p reports logs

echo "[INFO] Starting API automation tests..."
echo "[INFO] Target API: https://reqres.in"
echo "[INFO] Test Collection: reqres-api-automation.postman_collection.json"
echo "[INFO] Environment: reqres-environment.postman_environment.json"
echo

# Check if Newman is installed
if ! command -v newman &> /dev/null; then
    echo "[ERROR] Newman is not installed. Installing Newman..."
    npm install -g newman newman-reporter-html
    if [ $? -ne 0 ]; then
        echo "[ERROR] Failed to install Newman. Please install manually."
        exit 1
    fi
fi

echo "[INFO] Newman version:"
newman --version
echo

# Set timestamp for reports
timestamp=$(date +"%Y-%m-%d_%H-%M-%S")

echo "[INFO] Running complete test suite..."
echo "[INFO] Generating reports with timestamp: $timestamp"
echo

# Run the complete test suite with detailed reporting
newman run reqres-api-automation.postman_collection.json \
  -e reqres-environment.postman_environment.json \
  --reporters cli,html,json \
  --reporter-html-export reports/reqres-test-report-$timestamp.html \
  --reporter-json-export reports/reqres-test-results-$timestamp.json \
  --timeout 10000 \
  --verbose

if [ $? -eq 0 ]; then
    echo
    echo "[SUCCESS] All tests completed successfully!"
    echo "[INFO] Reports generated:"
    echo "  - HTML Report: reports/reqres-test-report-$timestamp.html"
    echo "  - JSON Report: reports/reqres-test-results-$timestamp.json"
else
    echo
    echo "[WARNING] Some tests may have failed. Check the reports for details."
    echo "[INFO] Reports generated:"
    echo "  - HTML Report: reports/reqres-test-report-$timestamp.html"
    echo "  - JSON Report: reports/reqres-test-results-$timestamp.json"
fi

echo
echo "[INFO] Test summary:"
echo "Reports location: $(pwd)/reports/"
ls -la reports/reqres-test-report-$timestamp.html 2>/dev/null || echo "HTML report generation may have failed"
ls -la reports/reqres-test-results-$timestamp.json 2>/dev/null || echo "JSON report generation may have failed"

echo
echo "============================================"
echo " Test execution completed"
echo "============================================"