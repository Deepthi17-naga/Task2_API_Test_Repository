# Multi-stage Docker build for API testing
FROM node:18-alpine AS base

# Set working directory
WORKDIR /app

# Install Newman and reporters globally
RUN npm install -g newman@6.0.0 \
    newman-reporter-html \
    newman-reporter-htmlextra \
    newman-reporter-json-summary \
    && npm cache clean --force

# Create necessary directories
RUN mkdir -p reports logs artifacts

# Copy test files
COPY *.json ./
COPY *.md ./

# Create test runner script
RUN echo '#!/bin/sh' > run-tests.sh && \
    echo 'echo "🚀 Starting API tests in Docker container..."' >> run-tests.sh && \
    echo 'echo "Environment: ${TEST_ENVIRONMENT:-production}"' >> run-tests.sh && \
    echo 'echo "Test Suite: ${TEST_SUITE:-all}"' >> run-tests.sh && \
    echo 'echo "Timestamp: $(date)"' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '# Function to run test suite' >> run-tests.sh && \
    echo 'run_test_suite() {' >> run-tests.sh && \
    echo '  local suite_name=$1' >> run-tests.sh && \
    echo '  local collection=$2' >> run-tests.sh && \
    echo '  local folder=$3' >> run-tests.sh && \
    echo '  local data_file=$4' >> run-tests.sh && \
    echo '  local timestamp=$(date +%Y%m%d_%H%M%S)' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  echo "🧪 Running $suite_name tests..."' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  # Build Newman command' >> run-tests.sh && \
    echo '  cmd="newman run $collection -e reqres-environment.postman_environment.json"' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  if [ -n "$folder" ]; then' >> run-tests.sh && \
    echo '    cmd="$cmd --folder \"$folder\""' >> run-tests.sh && \
    echo '  fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  if [ -n "$data_file" ]; then' >> run-tests.sh && \
    echo '    cmd="$cmd -d $data_file"' >> run-tests.sh && \
    echo '  fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  cmd="$cmd --reporters cli,html,htmlextra,json,json-summary"' >> run-tests.sh && \
    echo '  cmd="$cmd --reporter-html-export reports/${suite_name}-report-${timestamp}.html"' >> run-tests.sh && \
    echo '  cmd="$cmd --reporter-htmlextra-export reports/${suite_name}-detailed-${timestamp}.html"' >> run-tests.sh && \
    echo '  cmd="$cmd --reporter-json-export reports/${suite_name}-results-${timestamp}.json"' >> run-tests.sh && \
    echo '  cmd="$cmd --reporter-json-summary-export reports/${suite_name}-summary-${timestamp}.json"' >> run-tests.sh && \
    echo '  cmd="$cmd --timeout 15000 --verbose"' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  # Execute command' >> run-tests.sh && \
    echo '  eval $cmd' >> run-tests.sh && \
    echo '  local exit_code=$?' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  if [ $exit_code -eq 0 ]; then' >> run-tests.sh && \
    echo '    echo "✅ $suite_name tests completed successfully"' >> run-tests.sh && \
    echo '  else' >> run-tests.sh && \
    echo '    echo "❌ $suite_name tests failed with exit code $exit_code"' >> run-tests.sh && \
    echo '  fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '  return $exit_code' >> run-tests.sh && \
    echo '}' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '# Main execution' >> run-tests.sh && \
    echo 'case "${TEST_SUITE:-all}" in' >> run-tests.sh && \
    echo '  "user-management")' >> run-tests.sh && \
    echo '    run_test_suite "user-management" "reqres-api-automation.postman_collection.json" "User Management"' >> run-tests.sh && \
    echo '    ;;' >> run-tests.sh && \
    echo '  "all-user-ids")' >> run-tests.sh && \
    echo '    run_test_suite "all-user-ids" "test-all-user-ids.postman_collection.json" "" "all-user-ids.json"' >> run-tests.sh && \
    echo '    ;;' >> run-tests.sh && \
    echo '  "negative-tests")' >> run-tests.sh && \
    echo '    run_test_suite "negative-tests" "reqres-api-automation.postman_collection.json" "Negative Test Cases"' >> run-tests.sh && \
    echo '    ;;' >> run-tests.sh && \
    echo '  "schema-validation")' >> run-tests.sh && \
    echo '    run_test_suite "schema-validation" "reqres-api-automation.postman_collection.json"' >> run-tests.sh && \
    echo '    ;;' >> run-tests.sh && \
    echo '  "all"|*)' >> run-tests.sh && \
    echo '    echo "🎯 Running all test suites..."' >> run-tests.sh && \
    echo '    overall_exit_code=0' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '    run_test_suite "user-management" "reqres-api-automation.postman_collection.json" "User Management"' >> run-tests.sh && \
    echo '    if [ $? -ne 0 ]; then overall_exit_code=1; fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '    run_test_suite "all-user-ids" "test-all-user-ids.postman_collection.json" "" "all-user-ids.json"' >> run-tests.sh && \
    echo '    if [ $? -ne 0 ]; then overall_exit_code=1; fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '    run_test_suite "negative-tests" "reqres-api-automation.postman_collection.json" "Negative Test Cases"' >> run-tests.sh && \
    echo '    if [ $? -ne 0 ]; then overall_exit_code=1; fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '    run_test_suite "schema-validation" "reqres-api-automation.postman_collection.json"' >> run-tests.sh && \
    echo '    if [ $? -ne 0 ]; then overall_exit_code=1; fi' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo '    exit $overall_exit_code' >> run-tests.sh && \
    echo '    ;;' >> run-tests.sh && \
    echo 'esac' >> run-tests.sh && \
    echo '' >> run-tests.sh && \
    echo 'echo "🏁 Test execution completed at $(date)"' >> run-tests.sh && \
    chmod +x run-tests.sh

# Set default environment variables
ENV TEST_ENVIRONMENT=production
ENV TEST_SUITE=all

# Expose volume for reports
VOLUME ["/app/reports"]

# Default command
CMD ["./run-tests.sh"]

# Development stage with additional tools
FROM base AS development

# Install additional development tools
RUN apk add --no-cache curl jq git

# Add development utilities
RUN echo '#!/bin/sh' > debug-tests.sh && \
    echo 'echo "🔍 Debug Mode - API Test Environment"' >> debug-tests.sh && \
    echo 'echo "Newman version: $(newman --version)"' >> debug-tests.sh && \
    echo 'echo "Node version: $(node --version)"' >> debug-tests.sh && \
    echo 'echo "Available test files:"' >> debug-tests.sh && \
    echo 'ls -la *.json' >> debug-tests.sh && \
    echo 'echo "Environment variables:"' >> debug-tests.sh && \
    echo 'env | grep TEST_' >> debug-tests.sh && \
    chmod +x debug-tests.sh

# Production stage (minimal)
FROM base AS production

# Remove unnecessary files for production
RUN rm -rf /var/cache/apk/* /tmp/* /var/tmp/*

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD newman --version || exit 1

# Labels for metadata
LABEL maintainer="API Test Team"
LABEL description="Dockerized API testing with Newman and Postman collections"
LABEL version="1.0.0"

# CI stage for pipeline execution
FROM base AS ci

# Install CI-specific tools
RUN apk add --no-cache curl jq

# Add CI reporting script
RUN echo '#!/bin/sh' > generate-ci-report.sh && \
    echo 'echo "📊 Generating CI/CD report..."' >> generate-ci-report.sh && \
    echo 'timestamp=$(date +%Y%m%d_%H%M%S)' >> generate-ci-report.sh && \
    echo '' >> generate-ci-report.sh && \
    echo '# Create CI summary' >> generate-ci-report.sh && \
    echo 'echo "# 🤖 CI/CD API Test Report" > reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo 'echo "" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo 'echo "**Build:** ${BUILD_NUMBER:-unknown}" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo 'echo "**Environment:** ${TEST_ENVIRONMENT:-production}" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo 'echo "**Suite:** ${TEST_SUITE:-all}" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo 'echo "**Timestamp:** $(date)" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo 'echo "" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '' >> generate-ci-report.sh && \
    echo '# Process JSON results if available' >> generate-ci-report.sh && \
    echo 'if command -v jq >/dev/null 2>&1; then' >> generate-ci-report.sh && \
    echo '  echo "## 📈 Test Statistics" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '  echo "" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '  for json_file in reports/*-summary-*.json; do' >> generate-ci-report.sh && \
    echo '    if [ -f "$json_file" ]; then' >> generate-ci-report.sh && \
    echo '      suite_name=$(basename "$json_file" | cut -d- -f1)' >> generate-ci-report.sh && \
    echo '      echo "### $suite_name" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '      echo "- Tests: $(jq -r .run.stats.tests.total "$json_file" 2>/dev/null || echo "N/A")" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '      echo "- Passed: $(jq -r .run.stats.tests.passed "$json_file" 2>/dev/null || echo "N/A")" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '      echo "- Failed: $(jq -r .run.stats.tests.failed "$json_file" 2>/dev/null || echo "N/A")" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '      echo "" >> reports/ci-summary-${timestamp}.md' >> generate-ci-report.sh && \
    echo '    fi' >> generate-ci-report.sh && \
    echo '  done' >> generate-ci-report.sh && \
    echo 'fi' >> generate-ci-report.sh && \
    echo '' >> generate-ci-report.sh && \
    echo 'echo "✅ CI report generated: reports/ci-summary-${timestamp}.md"' >> generate-ci-report.sh && \
    chmod +x generate-ci-report.sh