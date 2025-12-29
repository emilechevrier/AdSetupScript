# Active Directory Testing Guide

Complete guide for testing AD configuration scripts in Docker environment.

## Prerequisites

- **Windows 10/11 Pro or Windows Server** with Docker Desktop installed
- **Docker Desktop** configured for Windows containers
- **8GB+ RAM** available for containers
- **Administrator privileges** on host machine

## Quick Start

### 1. Build and Start Test Environment

```powershell
# Navigate to project directory
cd c:\Users\chevriere\Documents\ADSetupScript

# Build Docker image
docker build -t ad-test-env .

# Run container with interactive PowerShell (single line)
docker run -it --name ad-test -v ${PWD}/ConfigurationFile:C:/Config -v ${PWD}:C:/Scripts ad-test-env
```

### 2. Install Active Directory Features

Inside the container:

```powershell
# Install AD Domain Services and required features
Install-WindowsFeature -Name AD-Domain-Services, RSAT-AD-PowerShell, RSAT-ADDS, RSAT-ADDS-Tools, GPMC -IncludeManagementTools

# System will restart - wait 60 seconds and reconnect
docker start ad-test
docker exec -it ad-test powershell
```

### 3. Create AD Forest

Inside the container after restart:

```powershell
# Create the AD Forest using your configuration
# This command creates the domain specified in ADConfiguration.json
$password = ConvertTo-SecureString "P@ssw0rd123!" -AsPlainText -Force
Install-ADDSForest `
  -DomainName "controlgmc.com" `
  -DomainNetbiosName "CONTROLGMC" `
  -SafeModeAdministratorPassword $password `
  -InstallDns `
  -NoRebootOnCompletion `
  -Force

# System will restart again - wait 60 seconds and reconnect
docker start ad-test
docker exec -it ad-test powershell
```

### 4. Apply Your Configuration

Inside the container after AD forest is created:

```powershell
# Navigate to scripts
cd C:\Scripts

# Run your configuration script to create groups, users, and apply settings from ADConfiguration.json
.\Configure-ServerAD.ps1 -ConfigFilePath "C:\Config\ADConfiguration.json"

# Apply Group Policies
.\Configure-GroupPolicies.ps1

# Apply File Permissions
.\Test-FileAccess.ps1
```

### 5. Run Tests

```powershell
# Run full test suite
C:\Scripts\Test-Environment.ps1 -FullTest

# Or run specific tests
C:\Scripts\Test-Environment.ps1 -ConfigureAD
C:\Scripts\Test-Environment.ps1 -TestPermissions
C:\Scripts\Test-Environment.ps1 -GenerateReport
```

## Testing Options

### Option A: Docker Compose (Multi-Container)

Best for testing complete environment with separate DC and File Server:

```powershell
# Start entire environment
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f ad-server

# Execute tests on AD server
docker-compose exec ad-server powershell C:\Scripts\Test-Environment.ps1 -FullTest

# Execute tests on file server
docker-compose exec file-server powershell C:\Scripts\Test-FileAccess.ps1 -Detailed

# Stop and cleanup
docker-compose down
```

### Option B: Single Container (Simplified)

Best for quick testing and development:

```powershell
# Run single container
docker run -it --name ad-test `
  -v ${PWD}/ConfigurationFile:C:/Config `
  -v ${PWD}:C:/Scripts `
  mcr.microsoft.com/windows/servercore:ltsc2022 `
  powershell

# Inside container - install AD
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Create AD Forest
Install-ADDSForest `
  -DomainName "controlgmc.com" `
  -DomainNetbiosName "CONTROLGMC" `
  -SafeModeAdministratorPassword (ConvertTo-SecureString "P@ssw0rd123!" -AsPlainText -Force) `
  -InstallDns `
  -Force

# Container will restart - reconnect
docker start ad-test
docker exec -it ad-test powershell

# Run your scripts
cd C:\Scripts
.\Configure-ServerAD.ps1
```

### Option C: Hyper-V VM (Most Realistic)

For production-like testing:

```powershell
# Create VM
New-VM -Name "AD-Test" `
  -MemoryStartupBytes 4GB `
  -Generation 2 `
  -NewVHDPath "C:\VMs\AD-Test.vhdx" `
  -NewVHDSizeBytes 60GB

# Add ISO and install Windows Server
# Then run your scripts normally
```

## Test Scenarios

### Test 1: User and Group Creation

```powershell
# Load config
$config = Get-Content C:\Config\ADConfiguration.json | ConvertFrom-Json

# Check groups
foreach($group in $config.userGroups) {
    $adGroup = Get-ADGroup -Filter "Name -eq '$($group.displayName)'" -ErrorAction SilentlyContinue
    if($adGroup) {
        Write-Host "✓ Group exists: $($group.displayName)" -ForegroundColor Green
    } else {
        Write-Host "✗ Group missing: $($group.displayName)" -ForegroundColor Red
    }
}

# Check users
foreach($user in $config.users) {
    $adUser = Get-ADUser -Filter "SamAccountName -eq '$($user.username)'" -ErrorAction SilentlyContinue
    if($adUser) {
        Write-Host "✓ User exists: $($user.username)" -ForegroundColor Green
    } else {
        Write-Host "✗ User missing: $($user.username)" -ForegroundColor Red
    }
}
```

### Test 2: File Permissions

```powershell
# Run file access tests
C:\Scripts\Test-FileAccess.ps1 -Detailed

# Test specific folder
$testFolder = "D:\SharedData\Accounting"
$acl = Get-Acl $testFolder

Write-Host "Permissions for $testFolder :"
$acl.Access | Format-Table IdentityReference, FileSystemRights, AccessControlType
```

### Test 3: Group Policy Application

```powershell
# List all GPOs
Get-GPO -All | Format-Table DisplayName, GpoStatus

# Check specific GPO
$gpo = Get-GPO -Name "User Restrictions"
Get-GPOReport -Guid $gpo.Id -ReportType Html -Path "C:\Config\GPO_Report.html"
```

### Test 4: Permission Inheritance

```powershell
# Test inheritance
$testFolder = "D:\SharedData\Engineering\TestSubfolder"
New-Item -Path $testFolder -ItemType Directory

$acl = Get-Acl $testFolder
Write-Host "Inherited Permissions:"
$acl.Access | Where-Object { $_.IsInherited } | Format-Table IdentityReference, FileSystemRights
```

### Test 5: Drive Restrictions

```powershell
# Test drive access
$fileConfig = Get-Content C:\Config\FileAccessConfiguration.json | ConvertFrom-Json

Write-Host "Testing Drive Restrictions..."
Write-Host "Allowed: $($fileConfig.fileServerConfiguration.systemDriveRestrictions.allowedDrive -join ', ')"
Write-Host "Denied: $($fileConfig.fileServerConfiguration.systemDriveRestrictions.restrictedDrives -join ', ')"

# Attempt to access C: drive as regular user (should fail)
# This requires impersonation or separate test account
```

### Test 6: Root Folder Creation

```powershell
# Load file config
$fileConfig = Get-Content C:\Config\FileAccessConfiguration.json | ConvertFrom-Json
$basePath = $fileConfig.fileServerConfiguration.basePath

# Test root creation permissions
$allowedGroups = $fileConfig.fileServerConfiguration.rootFolderCreationRules.allowedGroups
Write-Host "Groups that CAN create at root: $($allowedGroups -join ', ')"

$denyGroups = $fileConfig.fileServerConfiguration.rootFolderCreationRules.denyGroups
Write-Host "Groups that CANNOT create at root: $($denyGroups -join ', ')"

# Verify by attempting folder creation
# (requires user impersonation for proper testing)
```

## Automated Test Suite

Run comprehensive automated tests:

```powershell
# Full automated test
C:\Scripts\Test-Environment.ps1 -FullTest

# View results
Get-ChildItem C:\Config\TestResults_*.html | Sort-Object LastWriteTime -Descending | Select-Object -First 1 | Invoke-Item
```

## Troubleshooting

### Container won't start

```powershell
# Check Docker is running Windows containers
docker info | Select-String "OS/Arch"

# Switch to Windows containers
& "C:\Program Files\Docker\Docker\DockerCli.exe" -SwitchWindowsEngine
```

### AD installation fails

```powershell
# Check Windows feature availability
Get-WindowsFeature | Where-Object { $_.Name -like "*AD*" }

# Verify DNS is working
Resolve-DnsName localhost
```

### Permission errors

```powershell
# Run container as Administrator
docker run -it --privileged --name ad-test ...

# Or check execution policy
Get-ExecutionPolicy -List
Set-ExecutionPolicy Bypass -Scope Process
```

### Volume mount issues

```powershell
# Use absolute paths
docker run -v "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile:C:\Config" ...

# Check Docker settings -> Resources -> File Sharing
```

## Best Practices

1. **Always test in isolated environment first**
2. **Take snapshots before major changes** (if using VM)
3. **Test with non-admin users** to validate restrictions
4. **Verify inheritance works** by creating subfolders
5. **Document test results** for compliance
6. **Run tests after every configuration change**

## Sample Test Workflow

```powershell
# 1. Build environment
docker build -t ad-test-env .

# 2. Start container
docker run -it --name ad-test -v ${PWD}/ConfigurationFile:C:/Config -v ${PWD}:C:/Scripts ad-test-env

# 3. Inside container - Install AD Features
Install-WindowsFeature -Name AD-Domain-Services, RSAT-AD-PowerShell, RSAT-ADDS, RSAT-ADDS-Tools, GPMC -IncludeManagementTools

# 4. Wait for restart and reconnect
docker start ad-test
docker exec -it ad-test powershell

# 5. Create AD Forest
$password = ConvertTo-SecureString "P@ssw0rd123!" -AsPlainText -Force
Install-ADDSForest `
  -DomainName "controlgmc.com" `
  -DomainNetbiosName "CONTROLGMC" `
  -SafeModeAdministratorPassword $password `
  -InstallDns `
  -NoRebootOnCompletion `
  -Force

# 6. Wait for restart and reconnect again
docker start ad-test
docker exec -it ad-test powershell

# 7. Apply your configuration from ADConfiguration.json
cd C:\Scripts
.\Configure-ServerAD.ps1 -ConfigFilePath "C:\Config\ADConfiguration.json"

# 8. Apply Group Policies
.\Configure-GroupPolicies.ps1

# 9. Run tests to verify configuration
C:\Scripts\Test-Environment.ps1 -FullTest

# 10. Review results
Get-Content C:\Config\TestResults_*.csv | Select-Object -Last 20

# 11. Cleanup (on host machine)
exit
docker stop ad-test
docker rm ad-test
```

## Next Steps

After successful testing:

1. Review test reports in `ConfigurationFile\TestResults_*.html`
2. Fix any failures identified
3. Retest until all tests pass
4. Document any deviations from expected behavior
5. Proceed to production deployment with confidence

## Production Deployment

Once testing is complete:

```powershell
# 1. Backup existing AD (if updating)
# 2. Schedule maintenance window
# 3. Run scripts on production server
# 4. Validate with Test-Environment.ps1
# 5. Monitor for 24-48 hours
# 6. Document deployment
```

## Support

For issues:
- Check test reports in `ConfigurationFile\`
- Review Docker logs: `docker logs ad-test`
- Check Windows Event Viewer in container
- Verify configuration files are valid JSON
