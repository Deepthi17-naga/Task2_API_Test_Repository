# 🔐 Security Testing Integration with OWASP ZAP

## 📋 Overview

This guide demonstrates how to integrate **OWASP ZAP (Zed Attack Proxy)** security scanning into CI/CD pipelines for comprehensive API security testing. OWASP ZAP is a free, open-source web application security scanner that helps identify vulnerabilities in APIs and web applications.

## 🎯 Security Testing Objectives

### What OWASP ZAP Tests
- ✅ **SQL Injection** vulnerabilities
- ✅ **Cross-Site Scripting (XSS)** attacks
- ✅ **Authentication bypass** vulnerabilities
- ✅ **Authorization flaws** and privilege escalation
- ✅ **Input validation** weaknesses
- ✅ **SSL/TLS configuration** issues
- ✅ **HTTP security headers** validation
- ✅ **API endpoint enumeration** and discovery

### Integration Benefits
- 🔄 **Automated Security Scanning** in every deployment
- 📊 **Vulnerability Reports** with severity ratings
- 🚫 **Pipeline Blocking** for critical vulnerabilities
- 📈 **Security Trend Analysis** over time
- 🔔 **Automated Notifications** for security teams

---

## 🚀 CI/CD Pipeline Integrations

### 1. GitHub Actions Integration

#### Complete Workflow: `.github/workflows/security-testing.yml`

```yaml
name: API Security Testing with OWASP ZAP

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]
  schedule:
    - cron: '0 2 * * *'  # Daily security scan at 2 AM

env:
  ZAP_VERSION: '2.14.0'
  API_BASE_URL: 'https://reqres.in'

jobs:
  functional-tests:
    name: Functional API Tests
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Setup Node.js
      uses: actions/setup-node@v4
      with:
        node-version: '18'
        cache: 'npm'
        
    - name: Install Newman
      run: npm install -g newman newman-reporter-htmlextra
      
    - name: Run API Functional Tests
      run: |
        newman run reqres-api-automation.postman_collection.json \
          -e reqres-environment.postman_environment.json \
          --reporters cli,htmlextra \
          --reporter-htmlextra-export reports/functional-test-results.html \
          --bail
          
    - name: Upload Functional Test Reports
      uses: actions/upload-artifact@v4
      if: always()
      with:
        name: functional-test-reports
        path: reports/
        
  security-scan:
    name: OWASP ZAP Security Scan
    runs-on: ubuntu-latest
    needs: functional-tests
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Create ZAP directories
      run: |
        mkdir -p zap-reports
        mkdir -p zap-config
        
    - name: Create ZAP automation config
      run: |
        cat > zap-config/automation.yaml << 'EOF'
        env:
          contexts:
            - name: "Reqres API Context"
              urls:
                - "https://reqres.in"
              includePaths:
                - "https://reqres.in/api/.*"
              excludePaths: []
              authentication:
                method: "manual"
              sessionManagement:
                method: "cookie"
              technology:
                include:
                  - "JSON"
                  - "REST"
        
        jobs:
          - type: "passiveScan-config"
            parameters:
              maxAlertsPerRule: 10
              scanOnlyInScope: true
              
          - type: "spider"
            parameters:
              context: "Reqres API Context"
              url: "https://reqres.in"
              maxDuration: 5
              maxDepth: 3
              numberOfThreads: 5
              
          - type: "spiderAjax"
            parameters:
              context: "Reqres API Context" 
              url: "https://reqres.in"
              maxDuration: 5
              numberOfBrowsers: 1
              
          - type: "activeScan"
            parameters:
              context: "Reqres API Context"
              policy: "API-Minimal"
              maxRuleDurationInMins: 2
              maxScanDurationInMins: 10
              
          - type: "report"
            parameters:
              template: "traditional-html"
              reportDir: "/zap/wrk/reports"
              reportFile: "zap-security-report"
              
          - type: "report"
            parameters:
              template: "traditional-json"
              reportDir: "/zap/wrk/reports"
              reportFile: "zap-security-report"
              
          - type: "report"
            parameters:
              template: "traditional-xml"
              reportDir: "/zap/wrk/reports"
              reportFile: "zap-security-report"
        EOF
        
    - name: Run OWASP ZAP Security Scan
      uses: zaproxy/action-full-scan@v0.8.0
      with:
        target: 'https://reqres.in'
        rules_file_name: '.zap/rules.tsv'
        cmd_options: '-a -j -m 10 -T 60 -z "-configFile /zap/wrk/automation.yaml"'
        
    - name: Create ZAP rules file
      run: |
        mkdir -p .zap
        cat > .zap/rules.tsv << 'EOF'
        10038	IGNORE	(Weak Authentication Method)
        10055	IGNORE	(CSP Scanner)
        10096	IGNORE	(Timestamp Disclosure)
        10109	IGNORE	(Modern Web Application)
        EOF
        
    - name: Run ZAP Baseline Scan
      run: |
        docker run -v $(pwd):/zap/wrk/:rw \
          -v $(pwd)/zap-config:/zap/config:rw \
          -v $(pwd)/zap-reports:/zap/reports:rw \
          owasp/zap2docker-stable:${{ env.ZAP_VERSION }} \
          zap-baseline.py \
          -t ${{ env.API_BASE_URL }} \
          -J zap-reports/baseline-report.json \
          -H zap-reports/baseline-report.html \
          -x zap-reports/baseline-report.xml \
          -c zap-config/rules.conf \
          -I \
          -z "-silent"
          
    - name: Run ZAP Full Scan for Critical Endpoints
      run: |
        docker run -v $(pwd):/zap/wrk/:rw \
          -v $(pwd)/zap-reports:/zap/reports:rw \
          owasp/zap2docker-stable:${{ env.ZAP_VERSION }} \
          zap-full-scan.py \
          -t ${{ env.API_BASE_URL }}/api \
          -J zap-reports/full-scan-report.json \
          -H zap-reports/full-scan-report.html \
          -x zap-reports/full-scan-report.xml \
          -m 10 \
          -T 60 \
          -z "-silent"
          
    - name: Parse ZAP Results
      id: zap-results
      run: |
        # Parse JSON report for critical/high vulnerabilities
        CRITICAL_COUNT=$(jq '.site[0].alerts[] | select(.riskdesc | startswith("Critical")) | length' zap-reports/full-scan-report.json 2>/dev/null || echo "0")
        HIGH_COUNT=$(jq '.site[0].alerts[] | select(.riskdesc | startswith("High")) | length' zap-reports/full-scan-report.json 2>/dev/null || echo "0")
        MEDIUM_COUNT=$(jq '.site[0].alerts[] | select(.riskdesc | startswith("Medium")) | length' zap-reports/full-scan-report.json 2>/dev/null || echo "0")
        
        echo "critical-vulnerabilities=$CRITICAL_COUNT" >> $GITHUB_OUTPUT
        echo "high-vulnerabilities=$HIGH_COUNT" >> $GITHUB_OUTPUT
        echo "medium-vulnerabilities=$MEDIUM_COUNT" >> $GITHUB_OUTPUT
        
        echo "### 🔐 Security Scan Results" >> $GITHUB_STEP_SUMMARY
        echo "- **Critical Vulnerabilities**: $CRITICAL_COUNT" >> $GITHUB_STEP_SUMMARY
        echo "- **High Vulnerabilities**: $HIGH_COUNT" >> $GITHUB_STEP_SUMMARY
        echo "- **Medium Vulnerabilities**: $MEDIUM_COUNT" >> $GITHUB_STEP_SUMMARY
        
    - name: Security Gate - Fail on Critical Vulnerabilities
      if: steps.zap-results.outputs.critical-vulnerabilities > 0
      run: |
        echo "❌ SECURITY GATE FAILED: Critical vulnerabilities found!"
        echo "Critical vulnerabilities: ${{ steps.zap-results.outputs.critical-vulnerabilities }}"
        exit 1
        
    - name: Upload Security Reports
      uses: actions/upload-artifact@v4
      if: always()
      with:
        name: zap-security-reports
        path: zap-reports/
        
    - name: Comment PR with Security Results
      if: github.event_name == 'pull_request'
      uses: actions/github-script@v7
      with:
        script: |
          const critical = '${{ steps.zap-results.outputs.critical-vulnerabilities }}';
          const high = '${{ steps.zap-results.outputs.high-vulnerabilities }}';
          const medium = '${{ steps.zap-results.outputs.medium-vulnerabilities }}';
          
          const comment = `## 🔐 Security Scan Results
          
          | Severity | Count |
          |----------|-------|
          | Critical | ${critical} |
          | High | ${high} |
          | Medium | ${medium} |
          
          ${critical > 0 ? '❌ **Security Gate FAILED** - Critical vulnerabilities found!' : '✅ **Security Gate PASSED** - No critical vulnerabilities'}
          
          📊 Detailed reports are available in the workflow artifacts.`;
          
          github.rest.issues.createComment({
            issue_number: context.issue.number,
            owner: context.repo.owner,
            repo: context.repo.repo,
            body: comment
          });

  security-notification:
    name: Security Notification
    runs-on: ubuntu-latest
    needs: security-scan
    if: always()
    
    steps:
    - name: Notify Security Team
      run: |
        echo "🔔 Sending security scan notification..."
        # Add Slack, Teams, or email notification here
        echo "Security scan completed for ${{ github.repository }}"
```

### 2. Jenkins Pipeline Integration

#### Jenkinsfile with Security Testing

```groovy
pipeline {
    agent any
    
    environment {
        ZAP_VERSION = '2.14.0'
        API_BASE_URL = 'https://reqres.in'
        SECURITY_THRESHOLD_CRITICAL = '0'
        SECURITY_THRESHOLD_HIGH = '2'
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        
        stage('Setup Environment') {
            steps {
                sh '''
                    npm install -g newman newman-reporter-htmlextra
                    mkdir -p reports security-reports
                '''
            }
        }
        
        stage('Functional API Tests') {
            steps {
                script {
                    try {
                        sh '''
                            newman run reqres-api-automation.postman_collection.json \
                                -e reqres-environment.postman_environment.json \
                                --reporters cli,htmlextra \
                                --reporter-htmlextra-export reports/functional-tests.html \
                                --bail
                        '''
                    } catch (Exception e) {
                        currentBuild.result = 'UNSTABLE'
                        error("Functional tests failed: ${e.getMessage()}")
                    }
                }
            }
            post {
                always {
                    publishHTML([
                        allowMissing: false,
                        alwaysLinkToLastBuild: true,
                        keepAll: true,
                        reportDir: 'reports',
                        reportFiles: 'functional-tests.html',
                        reportName: 'Functional Test Report'
                    ])
                }
            }
        }
        
        stage('Security Scanning Setup') {
            steps {
                sh '''
                    # Create ZAP configuration
                    cat > zap-automation.yaml << 'EOF'
env:
  contexts:
    - name: "API Security Context"
      urls:
        - "${API_BASE_URL}"
      includePaths:
        - "${API_BASE_URL}/api/.*"

jobs:
  - type: "spider"
    parameters:
      maxDuration: 5
      maxDepth: 3
      
  - type: "activeScan"
    parameters:
      policy: "API-Minimal"
      maxRuleDurationInMins: 3
      maxScanDurationInMins: 15
      
  - type: "report"
    parameters:
      template: "traditional-json"
      reportDir: "/zap/wrk/security-reports"
      reportFile: "security-report"
EOF
                '''
            }
        }
        
        stage('OWASP ZAP Security Scan') {
            parallel {
                stage('Baseline Security Scan') {
                    steps {
                        script {
                            sh '''
                                docker run --rm \
                                    -v $(pwd):/zap/wrk/:rw \
                                    -v $(pwd)/security-reports:/zap/reports:rw \
                                    owasp/zap2docker-stable:${ZAP_VERSION} \
                                    zap-baseline.py \
                                    -t ${API_BASE_URL} \
                                    -J security-reports/baseline-report.json \
                                    -H security-reports/baseline-report.html \
                                    -x security-reports/baseline-report.xml \
                                    -I
                            '''
                        }
                    }
                }
                
                stage('API-Specific Security Scan') {
                    steps {
                        script {
                            sh '''
                                docker run --rm \
                                    -v $(pwd):/zap/wrk/:rw \
                                    -v $(pwd)/security-reports:/zap/reports:rw \
                                    owasp/zap2docker-stable:${ZAP_VERSION} \
                                    zap-api-scan.py \
                                    -t ${API_BASE_URL}/api \
                                    -f openapi \
                                    -J security-reports/api-scan-report.json \
                                    -H security-reports/api-scan-report.html \
                                    -x security-reports/api-scan-report.xml
                            '''
                        }
                    }
                }
            }
        }
        
        stage('Security Analysis') {
            steps {
                script {
                    def vulnerabilities = [:]
                    
                    // Parse security scan results
                    if (fileExists('security-reports/api-scan-report.json')) {
                        def scanResults = readJSON file: 'security-reports/api-scan-report.json'
                        
                        vulnerabilities.critical = 0
                        vulnerabilities.high = 0
                        vulnerabilities.medium = 0
                        vulnerabilities.low = 0
                        
                        if (scanResults.site && scanResults.site[0] && scanResults.site[0].alerts) {
                            scanResults.site[0].alerts.each { alert ->
                                switch (alert.riskdesc.toLowerCase()) {
                                    case ~/.*critical.*/:
                                        vulnerabilities.critical++
                                        break
                                    case ~/.*high.*/:
                                        vulnerabilities.high++
                                        break
                                    case ~/.*medium.*/:
                                        vulnerabilities.medium++
                                        break
                                    case ~/.*low.*/:
                                        vulnerabilities.low++
                                        break
                                }
                            }
                        }
                    }
                    
                    // Store results for later use
                    writeJSON file: 'security-summary.json', json: vulnerabilities
                    
                    echo """
Security Scan Summary:
- Critical: ${vulnerabilities.critical}
- High: ${vulnerabilities.high}
- Medium: ${vulnerabilities.medium}
- Low: ${vulnerabilities.low}
"""
                    
                    // Security gate evaluation
                    if (vulnerabilities.critical > SECURITY_THRESHOLD_CRITICAL.toInteger()) {
                        error("Security gate failed: ${vulnerabilities.critical} critical vulnerabilities found (threshold: ${SECURITY_THRESHOLD_CRITICAL})")
                    }
                    
                    if (vulnerabilities.high > SECURITY_THRESHOLD_HIGH.toInteger()) {
                        currentBuild.result = 'UNSTABLE'
                        echo "Warning: ${vulnerabilities.high} high vulnerabilities found (threshold: ${SECURITY_THRESHOLD_HIGH})"
                    }
                }
            }
        }
        
        stage('Security Reporting') {
            steps {
                script {
                    // Generate comprehensive security report
                    sh '''
                        cat > security-reports/security-summary.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Security Scan Summary</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .critical { color: #d32f2f; font-weight: bold; }
        .high { color: #f57c00; font-weight: bold; }
        .medium { color: #fbc02d; font-weight: bold; }
        .low { color: #388e3c; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
    </style>
</head>
<body>
    <h1>🔐 Security Scan Summary</h1>
    <h2>Build: ${BUILD_NUMBER}</h2>
    <h3>Target: ${API_BASE_URL}</h3>
    
    <table>
        <tr><th>Severity</th><th>Count</th><th>Status</th></tr>
EOF

                        # Add vulnerability counts to HTML report
                        if [ -f security-summary.json ]; then
                            python3 -c "
import json
with open('security-summary.json', 'r') as f:
    data = json.load(f)
    
critical = data.get('critical', 0)
high = data.get('high', 0)
medium = data.get('medium', 0)
low = data.get('low', 0)

print(f'        <tr><td class=\"critical\">Critical</td><td>{critical}</td><td>{\\'❌ FAIL\\' if critical > 0 else \\'✅ PASS\\'}</td></tr>')
print(f'        <tr><td class=\"high\">High</td><td>{high}</td><td>{\\'⚠️ WARN\\' if high > 2 else \\'✅ PASS\\'}</td></tr>')
print(f'        <tr><td class=\"medium\">Medium</td><td>{medium}</td><td>✅ INFO</td></tr>')
print(f'        <tr><td class=\"low\">Low</td><td>{low}</td><td>✅ INFO</td></tr>')
" >> security-reports/security-summary.html
                        fi

                        cat >> security-reports/security-summary.html << 'EOF'
    </table>
    
    <h3>📊 Detailed Reports</h3>
    <ul>
        <li><a href="baseline-report.html">Baseline Security Scan</a></li>
        <li><a href="api-scan-report.html">API Security Scan</a></li>
    </ul>
</body>
</html>
EOF
                    '''
                }
            }
            post {
                always {
                    publishHTML([
                        allowMissing: false,
                        alwaysLinkToLastBuild: true,
                        keepAll: true,
                        reportDir: 'security-reports',
                        reportFiles: '*.html',
                        reportName: 'Security Scan Reports'
                    ])
                    
                    archiveArtifacts artifacts: 'security-reports/**/*', allowEmptyArchive: true
                }
            }
        }
    }
    
    post {
        always {
            script {
                def vulnerabilities = [:]
                if (fileExists('security-summary.json')) {
                    vulnerabilities = readJSON file: 'security-summary.json'
                }
                
                // Send notification
                emailext (
                    subject: "Security Scan Results - ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                    body: """
Security scan completed for ${env.JOB_NAME} build #${env.BUILD_NUMBER}

Results:
- Critical: ${vulnerabilities.critical ?: 0}
- High: ${vulnerabilities.high ?: 0}
- Medium: ${vulnerabilities.medium ?: 0}
- Low: ${vulnerabilities.low ?: 0}

Build Status: ${currentBuild.result ?: 'SUCCESS'}

View detailed reports: ${env.BUILD_URL}Security_20Scan_20Reports/
""",
                    to: '$DEFAULT_RECIPIENTS'
                )
            }
        }
        
        failure {
            echo '❌ Pipeline failed - Security issues detected'
        }
        
        unstable {
            echo '⚠️ Pipeline unstable - Security warnings present'
        }
        
        success {
            echo '✅ Pipeline successful - No critical security issues'
        }
    }
}
```

### 3. Azure DevOps Pipeline Integration

#### azure-pipelines-security.yml

```yaml
trigger:
  branches:
    include:
      - main
      - develop

variables:
  zapVersion: '2.14.0'
  apiBaseUrl: 'https://reqres.in'
  securityThresholdCritical: 0
  securityThresholdHigh: 2

stages:
- stage: FunctionalTesting
  displayName: 'Functional API Tests'
  jobs:
  - job: RunAPITests
    displayName: 'Run Postman/Newman Tests'
    pool:
      vmImage: 'ubuntu-latest'
    
    steps:
    - task: NodeTool@0
      displayName: 'Install Node.js'
      inputs:
        versionSpec: '18.x'
        
    - script: |
        npm install -g newman newman-reporter-htmlextra
      displayName: 'Install Newman'
      
    - script: |
        newman run reqres-api-automation.postman_collection.json \
          -e reqres-environment.postman_environment.json \
          --reporters cli,htmlextra \
          --reporter-htmlextra-export $(Agent.TempDirectory)/functional-tests.html \
          --bail
      displayName: 'Run Functional Tests'
      
    - task: PublishHtmlReport@1
      displayName: 'Publish Functional Test Report'
      inputs:
        reportDir: '$(Agent.TempDirectory)'
        tabName: 'Functional Tests'

- stage: SecurityTesting
  displayName: 'Security Testing with OWASP ZAP'
  dependsOn: FunctionalTesting
  jobs:
  - job: SecurityScan
    displayName: 'OWASP ZAP Security Scan'
    pool:
      vmImage: 'ubuntu-latest'
    
    steps:
    - script: |
        mkdir -p $(Agent.TempDirectory)/security-reports
        mkdir -p $(Agent.TempDirectory)/zap-config
      displayName: 'Create Directories'
      
    - script: |
        cat > $(Agent.TempDirectory)/zap-config/automation.yaml << 'EOF'
        env:
          contexts:
            - name: "Azure DevOps API Security"
              urls:
                - "$(apiBaseUrl)"
              includePaths:
                - "$(apiBaseUrl)/api/.*"
        
        jobs:
          - type: "spider"
            parameters:
              context: "Azure DevOps API Security"
              url: "$(apiBaseUrl)"
              maxDuration: 5
              
          - type: "activeScan"
            parameters:
              context: "Azure DevOps API Security"
              policy: "API-Minimal"
              maxRuleDurationInMins: 3
              maxScanDurationInMins: 15
              
          - type: "report"
            parameters:
              template: "traditional-json"
              reportDir: "/zap/wrk/security-reports"
              reportFile: "zap-security-report"
        EOF
      displayName: 'Create ZAP Configuration'
      
    - script: |
        docker run --rm \
          -v $(Agent.TempDirectory):/zap/wrk/:rw \
          -v $(Agent.TempDirectory)/security-reports:/zap/reports:rw \
          owasp/zap2docker-stable:$(zapVersion) \
          zap-baseline.py \
          -t $(apiBaseUrl) \
          -J security-reports/baseline-report.json \
          -H security-reports/baseline-report.html \
          -x security-reports/baseline-report.xml \
          -I
      displayName: 'Run ZAP Baseline Scan'
      
    - script: |
        docker run --rm \
          -v $(Agent.TempDirectory):/zap/wrk/:rw \
          -v $(Agent.TempDirectory)/security-reports:/zap/reports:rw \
          owasp/zap2docker-stable:$(zapVersion) \
          zap-api-scan.py \
          -t $(apiBaseUrl)/api \
          -f openapi \
          -J security-reports/api-scan-report.json \
          -H security-reports/api-scan-report.html \
          -x security-reports/api-scan-report.xml
      displayName: 'Run ZAP API Scan'
      
    - script: |
        # Parse security results
        if [ -f "$(Agent.TempDirectory)/security-reports/api-scan-report.json" ]; then
          CRITICAL_COUNT=$(jq '[.site[0].alerts[] | select(.riskdesc | startswith("Critical"))] | length' $(Agent.TempDirectory)/security-reports/api-scan-report.json 2>/dev/null || echo "0")
          HIGH_COUNT=$(jq '[.site[0].alerts[] | select(.riskdesc | startswith("High"))] | length' $(Agent.TempDirectory)/security-reports/api-scan-report.json 2>/dev/null || echo "0")
          MEDIUM_COUNT=$(jq '[.site[0].alerts[] | select(.riskdesc | startswith("Medium"))] | length' $(Agent.TempDirectory)/security-reports/api-scan-report.json 2>/dev/null || echo "0")
          
          echo "##vso[task.setvariable variable=criticalVulns]$CRITICAL_COUNT"
          echo "##vso[task.setvariable variable=highVulns]$HIGH_COUNT"
          echo "##vso[task.setvariable variable=mediumVulns]$MEDIUM_COUNT"
          
          echo "🔐 Security Scan Results:"
          echo "- Critical: $CRITICAL_COUNT"
          echo "- High: $HIGH_COUNT"
          echo "- Medium: $MEDIUM_COUNT"
        fi
      displayName: 'Parse Security Results'
      
    - script: |
        if [ "$(criticalVulns)" -gt "$(securityThresholdCritical)" ]; then
          echo "❌ Security Gate Failed: $(criticalVulns) critical vulnerabilities found"
          exit 1
        fi
        
        if [ "$(highVulns)" -gt "$(securityThresholdHigh)" ]; then
          echo "⚠️ Security Warning: $(highVulns) high vulnerabilities found"
        fi
        
        echo "✅ Security Gate Passed"
      displayName: 'Security Gate Evaluation'
      
    - task: PublishHtmlReport@1
      displayName: 'Publish Security Reports'
      inputs:
        reportDir: '$(Agent.TempDirectory)/security-reports'
        tabName: 'Security Scan Results'
        
    - task: PublishBuildArtifacts@1
      displayName: 'Archive Security Reports'
      inputs:
        pathToPublish: '$(Agent.TempDirectory)/security-reports'
        artifactName: 'SecurityReports'

- stage: SecurityNotification
  displayName: 'Security Notification'
  dependsOn: SecurityTesting
  condition: always()
  jobs:
  - job: NotifyTeam
    displayName: 'Notify Security Team'
    pool:
      vmImage: 'ubuntu-latest'
    
    steps:
    - script: |
        echo "🔔 Security scan completed for $(Build.Repository.Name)"
        echo "Build: $(Build.BuildNumber)"
        echo "Results available in build artifacts"
      displayName: 'Security Notification'
```

### 4. GitLab CI Integration

#### .gitlab-ci-security.yml

```yaml
stages:
  - functional-test
  - security-scan
  - security-analysis
  - notification

variables:
  ZAP_VERSION: "2.14.0"
  API_BASE_URL: "https://reqres.in"
  SECURITY_THRESHOLD_CRITICAL: "0"
  SECURITY_THRESHOLD_HIGH: "2"

# Functional Testing Stage
functional-tests:
  stage: functional-test
  image: node:18-alpine
  before_script:
    - npm install -g newman newman-reporter-htmlextra
  script:
    - mkdir -p reports
    - |
      newman run reqres-api-automation.postman_collection.json \
        -e reqres-environment.postman_environment.json \
        --reporters cli,htmlextra \
        --reporter-htmlextra-export reports/functional-tests.html \
        --bail
  artifacts:
    reports:
      junit: reports/functional-tests.xml
    paths:
      - reports/
    expire_in: 1 week
  only:
    - main
    - develop
    - merge_requests

# Security Scanning Stage
zap-baseline-scan:
  stage: security-scan
  image: docker:latest
  services:
    - docker:dind
  before_script:
    - mkdir -p security-reports
  script:
    - |
      docker run --rm \
        -v $PWD:/zap/wrk/:rw \
        -v $PWD/security-reports:/zap/reports:rw \
        owasp/zap2docker-stable:$ZAP_VERSION \
        zap-baseline.py \
        -t $API_BASE_URL \
        -J security-reports/baseline-report.json \
        -H security-reports/baseline-report.html \
        -x security-reports/baseline-report.xml \
        -I
  artifacts:
    paths:
      - security-reports/
    expire_in: 1 week
    reports:
      junit: security-reports/baseline-report.xml
  allow_failure: true
  dependencies:
    - functional-tests

zap-api-scan:
  stage: security-scan
  image: docker:latest
  services:
    - docker:dind
  before_script:
    - mkdir -p security-reports
  script:
    - |
      docker run --rm \
        -v $PWD:/zap/wrk/:rw \
        -v $PWD/security-reports:/zap/reports:rw \
        owasp/zap2docker-stable:$ZAP_VERSION \
        zap-api-scan.py \
        -t $API_BASE_URL/api \
        -f openapi \
        -J security-reports/api-scan-report.json \
        -H security-reports/api-scan-report.html \
        -x security-reports/api-scan-report.xml
  artifacts:
    paths:
      - security-reports/
    expire_in: 1 week
    reports:
      junit: security-reports/api-scan-report.xml
  allow_failure: true
  dependencies:
    - functional-tests

# Security Analysis Stage
security-analysis:
  stage: security-analysis
  image: alpine:latest
  before_script:
    - apk add --no-cache jq python3
  script:
    - |
      # Parse security scan results
      CRITICAL_COUNT=0
      HIGH_COUNT=0
      MEDIUM_COUNT=0
      
      if [ -f "security-reports/api-scan-report.json" ]; then
        CRITICAL_COUNT=$(jq '[.site[0].alerts[]? | select(.riskdesc | startswith("Critical"))] | length' security-reports/api-scan-report.json 2>/dev/null || echo "0")
        HIGH_COUNT=$(jq '[.site[0].alerts[]? | select(.riskdesc | startswith("High"))] | length' security-reports/api-scan-report.json 2>/dev/null || echo "0")
        MEDIUM_COUNT=$(jq '[.site[0].alerts[]? | select(.riskdesc | startswith("Medium"))] | length' security-reports/api-scan-report.json 2>/dev/null || echo "0")
      fi
      
      echo "🔐 Security Scan Summary:"
      echo "- Critical: $CRITICAL_COUNT"
      echo "- High: $HIGH_COUNT"
      echo "- Medium: $MEDIUM_COUNT"
      
      # Create summary file
      cat > security-summary.json << EOF
      {
        "critical": $CRITICAL_COUNT,
        "high": $HIGH_COUNT,
        "medium": $MEDIUM_COUNT,
        "scan_date": "$(date -Iseconds)",
        "pipeline_id": "$CI_PIPELINE_ID",
        "commit_sha": "$CI_COMMIT_SHA"
      }
      EOF
      
      # Security gate evaluation
      if [ "$CRITICAL_COUNT" -gt "$SECURITY_THRESHOLD_CRITICAL" ]; then
        echo "❌ Security Gate FAILED: $CRITICAL_COUNT critical vulnerabilities found (threshold: $SECURITY_THRESHOLD_CRITICAL)"
        exit 1
      fi
      
      if [ "$HIGH_COUNT" -gt "$SECURITY_THRESHOLD_HIGH" ]; then
        echo "⚠️ Security Warning: $HIGH_COUNT high vulnerabilities found (threshold: $SECURITY_THRESHOLD_HIGH)"
      fi
      
      echo "✅ Security Gate PASSED"
  artifacts:
    paths:
      - security-summary.json
    expire_in: 1 week
  dependencies:
    - zap-baseline-scan
    - zap-api-scan

# Notification Stage
security-notification:
  stage: notification
  image: alpine:latest
  before_script:
    - apk add --no-cache curl jq
  script:
    - |
      if [ -f "security-summary.json" ]; then
        CRITICAL=$(jq -r '.critical' security-summary.json)
        HIGH=$(jq -r '.high' security-summary.json)
        MEDIUM=$(jq -r '.medium' security-summary.json)
        
        # Create notification message
        MESSAGE="🔐 Security Scan Results for $CI_PROJECT_NAME (Pipeline #$CI_PIPELINE_ID)
        
        Critical: $CRITICAL
        High: $HIGH
        Medium: $MEDIUM
        
        Pipeline: $CI_PIPELINE_URL
        Commit: $CI_COMMIT_SHA"
        
        echo "$MESSAGE"
        
        # Add Slack/Teams/Email notification here
        # Example Slack webhook:
        # curl -X POST -H 'Content-type: application/json' \
        #   --data "{\"text\":\"$MESSAGE\"}" \
        #   $SLACK_WEBHOOK_URL
      fi
  dependencies:
    - security-analysis
  when: always
```

---

## 📊 Security Report Analysis

### Understanding ZAP Results

#### Vulnerability Severity Levels

| Severity | Description | Action Required |
|----------|-------------|-----------------|
| **Critical** | Immediate security risk, exploitable vulnerabilities | 🚫 **BLOCK DEPLOYMENT** |
| **High** | Significant security risk, should be fixed soon | ⚠️ **WARN & TRACK** |
| **Medium** | Moderate security risk, fix in next release | 📋 **PLAN & FIX** |
| **Low** | Minor security concern, fix when convenient | 📝 **DOCUMENT & MONITOR** |

#### Common API Vulnerabilities Detected

```json
{
  "typical_api_vulnerabilities": {
    "injection_attacks": {
      "sql_injection": "Input validation bypass",
      "command_injection": "OS command execution",
      "ldap_injection": "Directory service attacks"
    },
    "authentication_issues": {
      "weak_authentication": "Poor credential handling",
      "session_management": "Session token vulnerabilities",
      "broken_access_control": "Authorization bypass"
    },
    "data_exposure": {
      "sensitive_data_exposure": "Unprotected sensitive information",
      "excessive_data_exposure": "Oversharing in API responses",
      "logging_issues": "Sensitive data in logs"
    },
    "configuration_issues": {
      "security_headers": "Missing security headers",
      "https_configuration": "SSL/TLS misconfigurations",
      "cors_misconfiguration": "Cross-origin resource sharing issues"
    }
  }
}
```

### Security Gate Configuration

#### Example Security Gate Rules

```yaml
# security-gate-config.yml
security_gates:
  production:
    critical_threshold: 0
    high_threshold: 0
    medium_threshold: 5
    action_on_violation: "block_deployment"
    
  staging:
    critical_threshold: 0
    high_threshold: 2
    medium_threshold: 10
    action_on_violation: "warn_and_continue"
    
  development:
    critical_threshold: 1
    high_threshold: 5
    medium_threshold: 20
    action_on_violation: "log_only"

notification_settings:
  slack_webhook: "${SLACK_WEBHOOK_URL}"
  email_recipients: ["security-team@company.com"]
  teams_webhook: "${TEAMS_WEBHOOK_URL}"
```

---

## 🔧 Advanced Security Testing Features

### 1. Custom ZAP Rules

```python
# custom-zap-rules.py
"""
Custom OWASP ZAP rules for API-specific security testing
"""

def check_api_versioning(msg):
    """Check for API versioning in URLs"""
    url = msg.getRequestHeader().getURI().toString()
    if '/api/' in url and not any(v in url for v in ['v1', 'v2', 'v3']):
        return "API endpoint missing version identifier"
    return None

def check_rate_limiting(msg):
    """Check for rate limiting headers"""
    response_headers = msg.getResponseHeader()
    rate_limit_headers = ['X-RateLimit-Limit', 'X-RateLimit-Remaining', 'Retry-After']
    
    if not any(header in response_headers.toString() for header in rate_limit_headers):
        return "API endpoint missing rate limiting headers"
    return None

def check_security_headers(msg):
    """Check for essential security headers"""
    response_headers = msg.getResponseHeader().toString()
    required_headers = [
        'X-Content-Type-Options',
        'X-Frame-Options', 
        'X-XSS-Protection',
        'Content-Security-Policy'
    ]
    
    missing_headers = [h for h in required_headers if h not in response_headers]
    if missing_headers:
        return f"Missing security headers: {', '.join(missing_headers)}"
    return None
```

### 2. API Security Test Cases

```javascript
// api-security-tests.js
/**
 * Additional security test cases for Postman/Newman
 */

// SQL Injection Test
pm.test("SQL Injection Protection", function () {
    const maliciousPayloads = [
        "' OR '1'='1",
        "'; DROP TABLE users; --",
        "1' UNION SELECT NULL, username, password FROM users --"
    ];
    
    maliciousPayloads.forEach(payload => {
        pm.sendRequest({
            url: pm.environment.get("base_url") + "/api/users/" + payload,
            method: 'GET'
        }, function (err, response) {
            pm.expect(response.code).to.not.equal(200);
            pm.expect(response.text()).to.not.include("SQL");
            pm.expect(response.text()).to.not.include("database");
        });
    });
});

// XSS Protection Test
pm.test("XSS Protection", function () {
    const xssPayloads = [
        "<script>alert('XSS')</script>",
        "javascript:alert('XSS')",
        "<img src=x onerror=alert('XSS')>"
    ];
    
    xssPayloads.forEach(payload => {
        pm.sendRequest({
            url: pm.environment.get("base_url") + "/api/users",
            method: 'POST',
            header: {
                'Content-Type': 'application/json'
            },
            body: {
                mode: 'raw',
                raw: JSON.stringify({
                    name: payload,
                    job: "tester"
                })
            }
        }, function (err, response) {
            pm.expect(response.text()).to.not.include("<script>");
            pm.expect(response.text()).to.not.include("javascript:");
        });
    });
});

// Authentication Bypass Test
pm.test("Authentication Required", function () {
    pm.sendRequest({
        url: pm.environment.get("base_url") + "/api/protected-endpoint",
        method: 'GET'
        // No authentication headers
    }, function (err, response) {
        pm.expect(response.code).to.be.oneOf([401, 403]);
    });
});

// Rate Limiting Test
pm.test("Rate Limiting Protection", function () {
    const requests = [];
    
    // Send multiple requests rapidly
    for (let i = 0; i < 10; i++) {
        requests.push(
            pm.sendRequest({
                url: pm.environment.get("base_url") + "/api/users",
                method: 'GET'
            })
        );
    }
    
    Promise.all(requests).then(responses => {
        const rateLimitedResponses = responses.filter(r => r.code === 429);
        pm.expect(rateLimitedResponses.length).to.be.greaterThan(0);
    });
});
```

---

## 📈 Security Metrics and Monitoring

### Security Dashboard Metrics

```json
{
  "security_kpis": {
    "vulnerability_trends": {
      "critical_vulnerabilities_per_month": 0,
      "high_vulnerabilities_per_month": 2,
      "medium_vulnerabilities_per_month": 8,
      "low_vulnerabilities_per_month": 15
    },
    "mean_time_to_remediation": {
      "critical": "< 24 hours",
      "high": "< 7 days", 
      "medium": "< 30 days",
      "low": "< 90 days"
    },
    "security_scan_coverage": {
      "endpoints_scanned": 95,
      "total_endpoints": 100,
      "coverage_percentage": 95
    },
    "compliance_status": {
      "owasp_top_10_coverage": 100,
      "sans_top_25_coverage": 92,
      "custom_rules_coverage": 85
    }
  }
}
```

This comprehensive security integration demonstrates professional-level security testing capabilities that can be immediately implemented in your CI/CD pipelines. The integration provides automated vulnerability detection, security gates, and comprehensive reporting across all major CI/CD platforms.