#!/usr/bin/env pwsh
# Local CI/CD Pipeline Simulation Script
# Compatible with PowerShell Core (cross-platform)

param(
    [string]$Environment = "local",
    [string]$TestSuite = "all",
    [switch]$OpenReport = $true,
    [switch]$Verbose = $false
)

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " 🤖 LOCAL CI/CD SIMULATION" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[INFO] Simulating CI/CD pipeline execution locally" -ForegroundColor Green
Write-Host "[INFO] This script mimics the CI/CD workflow for testing" -ForegroundColor Green
Write-Host ""

# Set environment variables
$BuildNumber = "local-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$TestResults = @{
    UserManagement = $null
    AllUserIds = $null
    NegativeTests = $null
    SchemaValidation = $null
}

Write-Host "[ENVIRONMENT]" -ForegroundColor Yellow
Write-Host "  TEST_ENVIRONMENT: $Environment" -ForegroundColor White
Write-Host "  TEST_SUITE: $TestSuite" -ForegroundColor White
Write-Host "  BUILD_NUMBER: $BuildNumber" -ForegroundColor White
Write-Host ""

# Create necessary directories
$Directories = @("reports", "logs", "artifacts")
foreach ($Dir in $Directories) {
    if (-not (Test-Path $Dir)) {
        New-Item -ItemType Directory -Path $Dir -Force | Out-Null
        Write-Host "[CREATED] Directory: $Dir" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "[STEP 1/6] Validating environment..." -ForegroundColor Magenta
Write-Host ""

# Check if Newman is installed
try {
    $NewmanVersion = newman --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[SUCCESS] Newman is available: $NewmanVersion" -ForegroundColor Green
    } else {
        throw "Newman not found"
    }
} catch {
    Write-Host "[ERROR] Newman is not installed. Installing Newman..." -ForegroundColor Red
    try {
        npm install -g newman newman-reporter-html newman-reporter-htmlextra newman-reporter-json-summary
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[SUCCESS] Newman installed successfully" -ForegroundColor Green
        } else {
            throw "Failed to install Newman"
        }
    } catch {
        Write-Host "[ERROR] Failed to install Newman. Please install manually." -ForegroundColor Red
        Write-Host "[COMMAND] npm install -g newman newman-reporter-html newman-reporter-htmlextra newman-reporter-json-summary" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host ""
Write-Host "[STEP 2/6] Validating test files..." -ForegroundColor Magenta
Write-Host ""

$RequiredFiles = @(
    "reqres-api-automation.postman_collection.json",
    "reqres-environment.postman_environment.json", 
    "test-all-user-ids.postman_collection.json",
    "all-user-ids.json"
)

foreach ($File in $RequiredFiles) {
    if (-not (Test-Path $File)) {
        Write-Host "[ERROR] Required file not found: $File" -ForegroundColor Red
        exit 1
    } else {
        Write-Host "[VALIDATED] $File" -ForegroundColor Green
    }
}

Write-Host "[SUCCESS] All required test files validated" -ForegroundColor Green

Write-Host ""
Write-Host "[STEP 3/6] Running parallel test suites..." -ForegroundColor Magenta
Write-Host ""

# Function to run Newman test
function Invoke-NewmanTest {
    param(
        [string]$TestName,
        [string]$Collection,
        [string]$Environment,
        [string]$Folder = $null,
        [string]$Data = $null,
        [string]$BuildNumber
    )
    
    Write-Host "[TEST SUITE] $TestName" -ForegroundColor Cyan
    
    $ReportPrefix = $TestName.ToLower().Replace(' ', '-')
    $NewmanArgs = @(
        "run", $Collection,
        "-e", $Environment,
        "--reporters", "cli,html,htmlextra,json,json-summary",
        "--reporter-html-export", "reports/$ReportPrefix-report-$BuildNumber.html",
        "--reporter-htmlextra-export", "reports/$ReportPrefix-detailed-$BuildNumber.html", 
        "--reporter-json-export", "reports/$ReportPrefix-results-$BuildNumber.json",
        "--reporter-json-summary-export", "reports/$ReportPrefix-summary-$BuildNumber.json",
        "--timeout", "15000"
    )
    
    if ($Folder) {
        $NewmanArgs += "--folder", $Folder
    }
    
    if ($Data) {
        $NewmanArgs += "-d", $Data
    }
    
    if ($Verbose) {
        $NewmanArgs += "--verbose"
    }
    
    try {
        & newman @NewmanArgs
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[SUCCESS] $TestName tests passed" -ForegroundColor Green
            return $true
        } else {
            Write-Host "[WARNING] $TestName tests had failures" -ForegroundColor Yellow
            return $false
        }
    } catch {
        Write-Host "[ERROR] Failed to execute $TestName tests: $_" -ForegroundColor Red
        return $false
    }
}

# Run test suites
$TestResults.UserManagement = Invoke-NewmanTest -TestName "User Management CRUD Tests" -Collection "reqres-api-automation.postman_collection.json" -Environment "reqres-environment.postman_environment.json" -Folder "User Management" -BuildNumber $BuildNumber

$TestResults.AllUserIds = Invoke-NewmanTest -TestName "All User IDs Tests" -Collection "test-all-user-ids.postman_collection.json" -Environment "reqres-environment.postman_environment.json" -Data "all-user-ids.json" -BuildNumber $BuildNumber

$TestResults.NegativeTests = Invoke-NewmanTest -TestName "Negative Test Cases" -Collection "reqres-api-automation.postman_collection.json" -Environment "reqres-environment.postman_environment.json" -Folder "Negative Test Cases" -BuildNumber $BuildNumber

$TestResults.SchemaValidation = Invoke-NewmanTest -TestName "Schema Validation Tests" -Collection "reqres-api-automation.postman_collection.json" -Environment "reqres-environment.postman_environment.json" -BuildNumber $BuildNumber

Write-Host ""
Write-Host "[STEP 4/6] Processing test results..." -ForegroundColor Magenta
Write-Host ""

# Generate CI/CD summary report
$SummaryPath = "reports/pipeline-summary-$BuildNumber.md"
$SummaryContent = @"
# 🤖 Local CI/CD Pipeline Summary

**Build Number:** $BuildNumber
**Environment:** $Environment  
**Test Suite:** $TestSuite
**Execution Date:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

## 📊 Test Suite Results

"@

foreach ($Test in $TestResults.GetEnumerator()) {
    $Status = if ($Test.Value) { "✅ PASSED" } else { "❌ FAILED" }
    $TestName = $Test.Key -replace '([A-Z])', ' $1' -replace '^ ', ''
    $SummaryContent += "- $Status $TestName Tests`n"
}

$SummaryContent += @"

## 📁 Generated Artifacts

"@

Get-ChildItem "reports/*.html" | ForEach-Object {
    $SummaryContent += "- [$($_.Name)]($($_.FullName))`n"
}

$SummaryContent += @"

## 🔍 Test Reports

- **Detailed HTML Reports**: Comprehensive test execution details with request/response data
- **JSON Results**: Machine-readable test results for automation integration  
- **Summary Reports**: High-level test execution overview
- **Pipeline Summary**: This comprehensive overview document

## 🚀 Next Steps

1. Review detailed HTML reports for test execution insights
2. Analyze JSON results for automation metrics
3. Archive artifacts for CI/CD integration reference
4. Monitor test trends and performance over time
5. Integrate findings into development workflow

---
*Generated by Local CI/CD Simulation Pipeline*
"@

$SummaryContent | Out-File -FilePath $SummaryPath -Encoding UTF8

Write-Host "[SUCCESS] Pipeline summary generated: $SummaryPath" -ForegroundColor Green

Write-Host ""
Write-Host "[STEP 5/6] Archiving artifacts..." -ForegroundColor Magenta
Write-Host ""

# Create artifacts archive
$ArtifactDir = "artifacts/$BuildNumber"
New-Item -ItemType Directory -Path $ArtifactDir -Force | Out-Null

Copy-Item "reports/*.html" -Destination $ArtifactDir -ErrorAction SilentlyContinue
Copy-Item "reports/*.json" -Destination $ArtifactDir -ErrorAction SilentlyContinue  
Copy-Item "reports/*.md" -Destination $ArtifactDir -ErrorAction SilentlyContinue

Write-Host "[SUCCESS] Artifacts archived in: $ArtifactDir" -ForegroundColor Green

Write-Host ""
Write-Host "[STEP 6/6] Pipeline completion..." -ForegroundColor Magenta
Write-Host ""

# Determine overall pipeline status
$PipelineStatus = if ($TestResults.Values -contains $false) { "FAILED" } else { "SUCCESS" }
$FailedTests = $TestResults.GetEnumerator() | Where-Object { $_.Value -eq $false }

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " 🤖 CI/CD PIPELINE RESULTS" -ForegroundColor Cyan  
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

$StatusColor = if ($PipelineStatus -eq "SUCCESS") { "Green" } else { "Red" }
Write-Host "[PIPELINE STATUS] $PipelineStatus" -ForegroundColor $StatusColor
Write-Host "[BUILD NUMBER] $BuildNumber" -ForegroundColor White
Write-Host "[TOTAL DURATION] Pipeline completed" -ForegroundColor White
Write-Host ""

Write-Host "[TEST RESULTS SUMMARY]" -ForegroundColor Yellow
foreach ($Test in $TestResults.GetEnumerator()) {
    $TestName = $Test.Key -replace '([A-Z])', ' $1' -replace '^ ', ''
    $Status = if ($Test.Value) { "✅ PASSED" } else { "❌ FAILED" }
    $Color = if ($Test.Value) { "Green" } else { "Red" }
    Write-Host "  $Status $TestName Tests" -ForegroundColor $Color
}

Write-Host ""
Write-Host "[ARTIFACTS GENERATED]" -ForegroundColor Yellow
Write-Host "  📄 HTML Reports: reports/*-report-$BuildNumber.html" -ForegroundColor White
Write-Host "  📊 JSON Results: reports/*-results-$BuildNumber.json" -ForegroundColor White
Write-Host "  📋 Summary: reports/pipeline-summary-$BuildNumber.md" -ForegroundColor White
Write-Host "  📁 Archive: artifacts/$BuildNumber/" -ForegroundColor White

Write-Host ""
Write-Host "[NEXT STEPS]" -ForegroundColor Yellow
Write-Host "  1. Review detailed HTML reports" -ForegroundColor White
Write-Host "  2. Check pipeline summary: reports/pipeline-summary-$BuildNumber.md" -ForegroundColor White
Write-Host "  3. Archive artifacts for CI/CD integration" -ForegroundColor White
Write-Host "  4. Monitor test trends and performance" -ForegroundColor White

Write-Host ""

if ($PipelineStatus -eq "SUCCESS") {
    Write-Host "[INFO] 🎉 All tests passed! Pipeline completed successfully." -ForegroundColor Green
    if ($OpenReport) {
        Write-Host "[INFO] Opening main test report..." -ForegroundColor Green
        Start-Process "reports/schema-validation-detailed-$BuildNumber.html"
    }
} else {
    Write-Host "[WARNING] ⚠️ Some tests failed. Review the reports for details." -ForegroundColor Yellow
    if ($OpenReport) {
        Write-Host "[INFO] Opening summary report..." -ForegroundColor Yellow
        Start-Process $SummaryPath
    }
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Local CI/CD simulation completed!" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Return appropriate exit code
if ($PipelineStatus -eq "FAILED") {
    exit 1
} else {
    exit 0
}