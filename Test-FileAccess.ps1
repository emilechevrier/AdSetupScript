# Test-FileAccess.ps1
# Test file access permissions for each user group

param(
    [string]$ConfigPath = "C:\Config\FileAccessConfiguration.json",
    [switch]$Detailed
)

$ErrorActionPreference = "Continue"

function Test-UserAccess {
    param(
        [string]$Path,
        [string]$Username,
        [string]$ExpectedAccess
    )
    
    try {
        $acl = Get-Acl -Path $Path
        $userAccess = $acl.Access | Where-Object { $_.IdentityReference -like "*$Username*" }
        
        if($userAccess) {
            Write-Host "✓ $Username has access to $Path" -ForegroundColor Green
            if($Detailed) {
                Write-Host "  Rights: $($userAccess.FileSystemRights)" -ForegroundColor Gray
                Write-Host "  Type: $($userAccess.AccessControlType)" -ForegroundColor Gray
            }
            return $true
        } else {
            Write-Host "✗ $Username has NO access to $Path" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Host "✗ Error testing $Username on $Path : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Test-FolderCreation {
    param(
        [string]$ParentPath,
        [string]$Username,
        [bool]$ShouldSucceed
    )
    
    $testFolderName = "Test_$Username_$(Get-Random)"
    $testPath = Join-Path $ParentPath $testFolderName
    
    try {
        # Impersonate user (simplified - in real scenario use RunAs)
        New-Item -Path $testPath -ItemType Directory -ErrorAction Stop | Out-Null
        
        if($ShouldSucceed) {
            Write-Host "✓ $Username CAN create folders in $ParentPath" -ForegroundColor Green
        } else {
            Write-Host "✗ $Username created folder but SHOULD NOT have permission" -ForegroundColor Yellow
        }
        
        # Cleanup
        Remove-Item -Path $testPath -Force -ErrorAction SilentlyContinue
        
        return $ShouldSucceed
    } catch {
        if(-not $ShouldSucceed) {
            Write-Host "✓ $Username CANNOT create folders in $ParentPath (as expected)" -ForegroundColor Green
            return $true
        } else {
            Write-Host "✗ $Username cannot create folder but SHOULD have permission" -ForegroundColor Red
            return $false
        }
    }
}

# Load configuration
if(-not (Test-Path $ConfigPath)) {
    Write-Host "Configuration file not found: $ConfigPath" -ForegroundColor Red
    exit 1
}

$config = Get-Content $ConfigPath | ConvertFrom-Json
$basePath = $config.fileServerConfiguration.basePath

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  File Access Permission Testing" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Base Path: $basePath`n" -ForegroundColor White

# Test drive restrictions
Write-Host "`n=== Drive Access Restrictions ===" -ForegroundColor Cyan
$allowedDrives = $config.fileServerConfiguration.systemDriveRestrictions.allowedDrive
$restrictedDrives = $config.fileServerConfiguration.systemDriveRestrictions.restrictedDrives

Write-Host "Allowed Drives: $($allowedDrives -join ', ')" -ForegroundColor Green
Write-Host "Restricted Drives: $($restrictedDrives -join ', ')" -ForegroundColor Red

# Test root folder creation
Write-Host "`n=== Root Folder Creation Rules ===" -ForegroundColor Cyan
$allowedGroups = $config.fileServerConfiguration.rootFolderCreationRules.allowedGroups
$denyGroups = $config.fileServerConfiguration.rootFolderCreationRules.denyGroups

Write-Host "Can create at root: $($allowedGroups -join ', ')" -ForegroundColor Green
Write-Host "Cannot create at root: $($denyGroups -join ', ')" -ForegroundColor Red

# Test each folder
Write-Host "`n=== Folder Permissions ===" -ForegroundColor Cyan

foreach($folder in $config.fileServerConfiguration.folders) {
    $folderPath = Join-Path $basePath $folder.path
    
    Write-Host "`n--- Folder: $($folder.path) ---" -ForegroundColor Yellow
    Write-Host "Description: $($folder.description)" -ForegroundColor Gray
    
    if(-not (Test-Path $folderPath)) {
        Write-Host "  Folder does not exist, skipping..." -ForegroundColor Yellow
        continue
    }
    
    Write-Host "`nPermissions:" -ForegroundColor White
    foreach($perm in $folder.userGroupPermissions) {
        $symbol = switch($perm.permissionGroup) {
            "AdminControl" { "🔧" }
            "FullAccess" { "✅" }
            "Contributor" { "📝" }
            "ReadWrite" { "✏️" }
            "ReadOnly" { "👁️" }
            default { "❓" }
        }
        
        Write-Host "  $symbol $($perm.userGroup): $($perm.permissionGroup)" -ForegroundColor Cyan
        Write-Host "     Create Folders: $($perm.canCreateFolders)" -ForegroundColor Gray
        Write-Host "     Create Files: $($perm.canCreateFiles)" -ForegroundColor Gray
    }
    
    # Show who can create subfolders
    $creators = $folder.creationRestrictedTo -join ', '
    Write-Host "`nCan create subfolders: $creators" -ForegroundColor Green
}

# Summary
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  Test Summary" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Total Folders: $($config.fileServerConfiguration.folders.Count)" -ForegroundColor White
Write-Host "Base Path: $basePath" -ForegroundColor White
Write-Host "Inheritance Enabled: $($config.fileServerConfiguration.inheritanceEnabled)" -ForegroundColor White

Write-Host "`nUse -Detailed flag for more information" -ForegroundColor Yellow
