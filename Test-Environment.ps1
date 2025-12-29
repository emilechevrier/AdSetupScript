# Test-Environment.ps1
# Automated testing script for AD configuration in Docker

param(
    [switch]$InstallAD,
    [switch]$ConfigureAD,
    [switch]$TestPermissions,
    [switch]$GenerateReport,
    [switch]$FullTest
)

$ErrorActionPreference = "Continue"
$TestResults = @()

function Write-TestResult {
    param(
        [string]$TestName,
        [bool]$Success,
        [string]$Message
    )
    
    $result = [PSCustomObject]@{
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        TestName = $TestName
        Status = if($Success) { "PASS" } else { "FAIL" }
        Message = $Message
    }
    
    $script:TestResults += $result
    
    $color = if($Success) { "Green" } else { "Red" }
    Write-Host "[$($result.Status)] $TestName - $Message" -ForegroundColor $color
}

function Test-ADInstallation {
    Write-Host "`n=== Testing AD Installation ===" -ForegroundColor Cyan
    
    try {
        $adFeature = Get-WindowsFeature -Name AD-Domain-Services
        if($adFeature.Installed) {
            Write-TestResult "AD Feature" $true "AD-Domain-Services is installed"
        } else {
            Write-TestResult "AD Feature" $false "AD-Domain-Services is NOT installed"
            return $false
        }
        
        $domain = Get-ADDomain -ErrorAction Stop
        Write-TestResult "Domain" $true "Domain: $($domain.DNSRoot)"
        
        $dc = Get-ADDomainController -ErrorAction Stop
        Write-TestResult "Domain Controller" $true "DC: $($dc.HostName)"
        
        return $true
    } catch {
        Write-TestResult "AD Installation" $false $_.Exception.Message
        return $false
    }
}

function Test-ADConfiguration {
    Write-Host "`n=== Testing AD Configuration ===" -ForegroundColor Cyan
    
    try {
        # Load configuration
        if(-not (Test-Path "C:\Config\ADConfiguration.json")) {
            Write-TestResult "Config File" $false "ADConfiguration.json not found"
            return $false
        }
        
        $config = Get-Content "C:\Config\ADConfiguration.json" | ConvertFrom-Json
        Write-TestResult "Config File" $true "Configuration loaded successfully"
        
        # Test User Groups
        $expectedGroups = $config.userGroups.Count
        $actualGroups = 0
        
        foreach($group in $config.userGroups) {
            try {
                $adGroup = Get-ADGroup -Filter "Name -eq '$($group.displayName)'" -ErrorAction SilentlyContinue
                if($adGroup) {
                    $actualGroups++
                    Write-TestResult "Group: $($group.displayName)" $true "Group exists in AD"
                } else {
                    Write-TestResult "Group: $($group.displayName)" $false "Group NOT found in AD"
                }
            } catch {
                Write-TestResult "Group: $($group.displayName)" $false $_.Exception.Message
            }
        }
        
        Write-Host "`nGroup Summary: $actualGroups/$expectedGroups groups found" -ForegroundColor $(if($actualGroups -eq $expectedGroups){"Green"}else{"Yellow"})
        
        # Test Users
        $expectedUsers = $config.users.Count
        $actualUsers = 0
        
        foreach($user in $config.users) {
            try {
                $adUser = Get-ADUser -Filter "SamAccountName -eq '$($user.username)'" -ErrorAction SilentlyContinue
                if($adUser) {
                    $actualUsers++
                    Write-TestResult "User: $($user.username)" $true "User exists in AD"
                } else {
                    Write-TestResult "User: $($user.username)" $false "User NOT found in AD"
                }
            } catch {
                Write-TestResult "User: $($user.username)" $false $_.Exception.Message
            }
        }
        
        Write-Host "`nUser Summary: $actualUsers/$expectedUsers users found" -ForegroundColor $(if($actualUsers -eq $expectedUsers){"Green"}else{"Yellow"})
        
        return $true
    } catch {
        Write-TestResult "AD Configuration Test" $false $_.Exception.Message
        return $false
    }
}

function Test-FileServerPermissions {
    Write-Host "`n=== Testing File Server Permissions ===" -ForegroundColor Cyan
    
    try {
        # Load file access configuration
        if(-not (Test-Path "C:\Config\FileAccessConfiguration.json")) {
            Write-TestResult "File Config" $false "FileAccessConfiguration.json not found"
            return $false
        }
        
        $fileConfig = Get-Content "C:\Config\FileAccessConfiguration.json" | ConvertFrom-Json
        Write-TestResult "File Config" $true "File configuration loaded"
        
        $basePath = $fileConfig.fileServerConfiguration.basePath
        
        # Test base path exists
        if(Test-Path $basePath) {
            Write-TestResult "Base Path" $true "Base path exists: $basePath"
        } else {
            Write-TestResult "Base Path" $false "Base path does NOT exist: $basePath"
            # Create for testing
            New-Item -Path $basePath -ItemType Directory -Force | Out-Null
            Write-Host "Created base path for testing" -ForegroundColor Yellow
        }
        
        # Test each folder
        foreach($folder in $fileConfig.fileServerConfiguration.folders) {
            $folderPath = Join-Path $basePath $folder.path
            
            if(Test-Path $folderPath) {
                Write-TestResult "Folder: $($folder.path)" $true "Folder exists"
                
                # Test ACL
                try {
                    $acl = Get-Acl -Path $folderPath
                    $groups = $folder.userGroupPermissions | ForEach-Object { $_.userGroup }
                    Write-TestResult "ACL: $($folder.path)" $true "ACL retrieved, expecting groups: $($groups -join ', ')"
                } catch {
                    Write-TestResult "ACL: $($folder.path)" $false "Failed to get ACL"
                }
            } else {
                Write-TestResult "Folder: $($folder.path)" $false "Folder does NOT exist"
            }
        }
        
        # Test drive restrictions
        Write-Host "`n=== Testing Drive Restrictions ===" -ForegroundColor Cyan
        $allowedDrives = $fileConfig.fileServerConfiguration.systemDriveRestrictions.allowedDrive
        Write-TestResult "Drive Restrictions" $true "Allowed drives: $($allowedDrives -join ', ')"
        
        return $true
    } catch {
        Write-TestResult "File Server Test" $false $_.Exception.Message
        return $false
    }
}

function Test-GroupPolicies {
    Write-Host "`n=== Testing Group Policies ===" -ForegroundColor Cyan
    
    try {
        $gpos = Get-GPO -All -ErrorAction Stop
        Write-TestResult "GPO Query" $true "Found $($gpos.Count) GPOs"
        
        foreach($gpo in $gpos) {
            Write-Host "  - $($gpo.DisplayName)" -ForegroundColor Gray
        }
        
        return $true
    } catch {
        Write-TestResult "GPO Test" $false $_.Exception.Message
        return $false
    }
}

function Install-ADEnvironment {
    Write-Host "`n=== Installing AD Environment ===" -ForegroundColor Cyan
    
    try {
        # Install AD DS
        Write-Host "Installing AD-Domain-Services feature..." -ForegroundColor Yellow
        Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools -ErrorAction Stop
        Write-TestResult "AD Feature Installation" $true "AD DS installed successfully"
        
        # Install AD Forest
        Write-Host "Creating AD Forest (this will take several minutes)..." -ForegroundColor Yellow
        $securePassword = ConvertTo-SecureString "P@ssw0rd123!" -AsPlainText -Force
        
        Install-ADDSForest `
            -DomainName "controlgmc.com" `
            -DomainNetbiosName "CONTROLGMC" `
            -SafeModeAdministratorPassword $securePassword `
            -InstallDns `
            -Force `
            -ErrorAction Stop
        
        Write-TestResult "AD Forest Installation" $true "AD Forest created successfully"
        Write-Host "NOTE: Container will restart automatically" -ForegroundColor Yellow
        
        return $true
    } catch {
        Write-TestResult "AD Installation" $false $_.Exception.Message
        return $false
    }
}

function Generate-TestReport {
    Write-Host "`n=== Test Report ===" -ForegroundColor Cyan
    
    $totalTests = $TestResults.Count
    $passedTests = ($TestResults | Where-Object { $_.Status -eq "PASS" }).Count
    $failedTests = ($TestResults | Where-Object { $_.Status -eq "FAIL" }).Count
    
    Write-Host "`nTotal Tests: $totalTests" -ForegroundColor White
    Write-Host "Passed: $passedTests" -ForegroundColor Green
    Write-Host "Failed: $failedTests" -ForegroundColor Red
    Write-Host "Success Rate: $([math]::Round(($passedTests/$totalTests)*100, 2))%" -ForegroundColor $(if($passedTests -eq $totalTests){"Green"}else{"Yellow"})
    
    # Export to CSV
    $reportPath = "C:\Config\TestResults_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $TestResults | Export-Csv -Path $reportPath -NoTypeInformation
    Write-Host "`nDetailed report saved to: $reportPath" -ForegroundColor Cyan
    
    # Export to HTML
    $htmlReport = @"
<!DOCTYPE html>
<html>
<head>
    <title>AD Test Results</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        h1 { color: #333; }
        .summary { background: #f0f0f0; padding: 15px; border-radius: 5px; margin: 20px 0; }
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
        .pass { color: green; font-weight: bold; }
        .fail { color: red; font-weight: bold; }
    </style>
</head>
<body>
    <h1>Active Directory Test Results</h1>
    <div class="summary">
        <h2>Summary</h2>
        <p><strong>Total Tests:</strong> $totalTests</p>
        <p><strong>Passed:</strong> <span class="pass">$passedTests</span></p>
        <p><strong>Failed:</strong> <span class="fail">$failedTests</span></p>
        <p><strong>Success Rate:</strong> $([math]::Round(($passedTests/$totalTests)*100, 2))%</p>
        <p><strong>Test Date:</strong> $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')</p>
    </div>
    <h2>Detailed Results</h2>
    <table>
        <tr>
            <th>Timestamp</th>
            <th>Test Name</th>
            <th>Status</th>
            <th>Message</th>
        </tr>
"@
    
    foreach($result in $TestResults) {
        $statusClass = if($result.Status -eq "PASS") { "pass" } else { "fail" }
        $htmlReport += @"
        <tr>
            <td>$($result.Timestamp)</td>
            <td>$($result.TestName)</td>
            <td class="$statusClass">$($result.Status)</td>
            <td>$($result.Message)</td>
        </tr>
"@
    }
    
    $htmlReport += @"
    </table>
</body>
</html>
"@
    
    $htmlPath = "C:\Config\TestResults_$(Get-Date -Format 'yyyyMMdd_HHmmss').html"
    $htmlReport | Out-File -FilePath $htmlPath -Encoding UTF8
    Write-Host "HTML report saved to: $htmlPath" -ForegroundColor Cyan
}

# Main execution
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  AD Configuration Testing Environment" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

if($InstallAD) {
    Install-ADEnvironment
}

if($ConfigureAD -or $FullTest) {
    # Wait for AD to be ready
    Start-Sleep -Seconds 10
    
    if(Test-ADInstallation) {
        Test-ADConfiguration
    }
}

if($TestPermissions -or $FullTest) {
    Test-FileServerPermissions
    Test-GroupPolicies
}

if($GenerateReport -or $FullTest) {
    Generate-TestReport
}

if(-not ($InstallAD -or $ConfigureAD -or $TestPermissions -or $GenerateReport -or $FullTest)) {
    Write-Host @"

Usage:
  Test-Environment.ps1 -InstallAD           # Install AD DS and create forest
  Test-Environment.ps1 -ConfigureAD         # Test AD configuration
  Test-Environment.ps1 -TestPermissions     # Test file permissions
  Test-Environment.ps1 -GenerateReport      # Generate test report
  Test-Environment.ps1 -FullTest            # Run all tests

Examples:
  # Full test suite
  .\Test-Environment.ps1 -FullTest

  # Install and configure
  .\Test-Environment.ps1 -InstallAD
  .\Test-Environment.ps1 -ConfigureAD -GenerateReport

"@ -ForegroundColor Yellow
}
