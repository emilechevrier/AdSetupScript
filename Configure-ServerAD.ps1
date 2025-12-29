<#
.SYNOPSIS
    Configures Windows Server 2025 file permissions and Active Directory based on standardized configuration file

.DESCRIPTION
    This script reads the ADConfiguration.json file and:
    - Creates Active Directory security groups
    - Creates user accounts
    - Sets up file server folder structure
    - Applies NTFS permissions with inheritance
    - Configures default restrictive permissions (AdminIT only for unspecified resources)

.PARAMETER ConfigFilePath
    Path to the ADConfiguration.json file

.PARAMETER CreateFolders
    Create the folder structure if it doesn't exist

.PARAMETER WhatIf
    Shows what would be changed without making actual changes

.PARAMETER Force
    Skip confirmation prompts

.EXAMPLE
    .\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json" -CreateFolders

.EXAMPLE
    .\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json" -WhatIf

.NOTES
    Requires: 
    - Active Directory PowerShell module
    - Run as Domain Administrator
    - Windows Server 2025 or Windows Server 2022
    
    This script must be run on a Domain Controller or a server with RSAT installed
#>

[CmdletBinding(SupportsShouldProcess=$true)]
param(
    [Parameter(Mandatory=$false)]
    [string]$ConfigFilePath = ".\ConfigurationFile\ADConfiguration.json",
    
    [Parameter(Mandatory=$false)]
    [switch]$CreateFolders,
    
    [Parameter(Mandatory=$false)]
    [switch]$WhatIf,
    
    [Parameter(Mandatory=$false)]
    [switch]$Force
)

#Requires -RunAsAdministrator

# Check if Active Directory module is available
Write-Host "`nChecking for Active Directory module..." -ForegroundColor Cyan
if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Host "Active Directory module not found." -ForegroundColor Red
    Write-Host "Please install RSAT-AD-PowerShell feature:" -ForegroundColor Yellow
    Write-Host "  Install-WindowsFeature RSAT-AD-PowerShell" -ForegroundColor White
    exit 1
}

Import-Module ActiveDirectory -ErrorAction Stop
Write-Host "Active Directory module loaded successfully" -ForegroundColor Green

# Import configuration
Write-Host "`nLoading configuration from: $ConfigFilePath" -ForegroundColor Cyan
if (-not (Test-Path $ConfigFilePath)) {
    Write-Host "Configuration file not found: $ConfigFilePath" -ForegroundColor Red
    exit 1
}

try {
    $config = Get-Content $ConfigFilePath -Raw | ConvertFrom-Json
    Write-Host "Configuration loaded successfully" -ForegroundColor Green
    Write-Host "  Domain: $($config.domain.name)" -ForegroundColor White
    Write-Host "  Groups: $($config.groups.Count)" -ForegroundColor White
    Write-Host "  Users: $($config.users.Count)" -ForegroundColor White
    Write-Host "  File Server Base: $($config.fileServerConfiguration.basePath)" -ForegroundColor White
} catch {
    Write-Host "Failed to load configuration: $_" -ForegroundColor Red
    exit 1
}

# Get domain information
try {
    $domain = Get-ADDomain
    Write-Host "`nConnected to domain: $($domain.DNSRoot)" -ForegroundColor Green
} catch {
    Write-Host "Failed to connect to Active Directory: $_" -ForegroundColor Red
    exit 1
}

# Function to create or update AD group
function Set-ADGroupFromConfig {
    param(
        [Parameter(Mandatory=$true)]
        $GroupConfig
    )
    
    $groupName = $GroupConfig.name
    Write-Host "`n  Processing group: $groupName" -ForegroundColor Cyan
    
    try {
        $existingGroup = Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue
        
        if ($existingGroup) {
            Write-Host "    Group already exists: $groupName" -ForegroundColor Yellow
            
            if ($PSCmdlet.ShouldProcess($groupName, "Update group description")) {
                Set-ADGroup -Identity $groupName -Description $GroupConfig.description
                Write-Host "    Updated group description" -ForegroundColor Green
            }
        } else {
            if ($PSCmdlet.ShouldProcess($groupName, "Create group")) {
                New-ADGroup -Name $groupName `
                    -DisplayName $GroupConfig.displayName `
                    -Description $GroupConfig.description `
                    -GroupCategory Security `
                    -GroupScope Global
                
                Write-Host "    Created new group: $groupName" -ForegroundColor Green
            }
        }
        
        return $groupName
    } catch {
        Write-Host "    Error processing group $groupName : $_" -ForegroundColor Red
        return $null
    }
}

# Function to create or update AD user
function Set-ADUserFromConfig {
    param(
        [Parameter(Mandatory=$true)]
        $UserConfig,
        
        [Parameter(Mandatory=$true)]
        [string]$DefaultPassword
    )
    
    $username = $UserConfig.username
    Write-Host "`n  Processing user: $username" -ForegroundColor Cyan
    
    try {
        $existingUser = Get-ADUser -Filter "SamAccountName -eq '$username'" -ErrorAction SilentlyContinue
        
        $securePassword = ConvertTo-SecureString $DefaultPassword -AsPlainText -Force
        
        if ($existingUser) {
            Write-Host "    User already exists: $username" -ForegroundColor Yellow
            
            if ($PSCmdlet.ShouldProcess($username, "Update user")) {
                Set-ADUser -Identity $username `
                    -GivenName $UserConfig.firstName `
                    -Surname $UserConfig.lastName `
                    -DisplayName "$($UserConfig.firstName) $($UserConfig.lastName)" `
                    -EmailAddress $UserConfig.email `
                    -Enabled $UserConfig.enabled
                
                Write-Host "    Updated user information" -ForegroundColor Green
            }
        } else {
            if ($PSCmdlet.ShouldProcess($username, "Create user")) {
                New-ADUser -SamAccountName $username `
                    -UserPrincipalName $UserConfig.email `
                    -Name "$($UserConfig.firstName) $($UserConfig.lastName)" `
                    -GivenName $UserConfig.firstName `
                    -Surname $UserConfig.lastName `
                    -DisplayName "$($UserConfig.firstName) $($UserConfig.lastName)" `
                    -EmailAddress $UserConfig.email `
                    -AccountPassword $securePassword `
                    -Enabled $UserConfig.enabled `
                    -ChangePasswordAtLogon $true
                
                Write-Host "    Created new user: $username" -ForegroundColor Green
            }
        }
        
        # Add user to groups
        foreach ($groupName in $UserConfig.groups) {
            try {
                $group = Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction Stop
                $members = Get-ADGroupMember -Identity $groupName -ErrorAction Stop
                
                if ($members.SamAccountName -notcontains $username) {
                    if ($PSCmdlet.ShouldProcess("$username to $groupName", "Add user to group")) {
                        Add-ADGroupMember -Identity $groupName -Members $username
                        Write-Host "    Added to group: $groupName" -ForegroundColor Green
                    }
                } else {
                    Write-Host "    Already member of: $groupName" -ForegroundColor Gray
                }
            } catch {
                Write-Host "    Error adding to group $groupName : $_" -ForegroundColor Red
            }
        }
        
    } catch {
        Write-Host "    Error processing user $username : $_" -ForegroundColor Red
    }
}

# Function to set NTFS permissions
function Set-FolderPermissions {
    param(
        [Parameter(Mandatory=$true)]
        [string]$FolderPath,
        
        [Parameter(Mandatory=$true)]
        $PermissionConfig,
        
        [Parameter(Mandatory=$true)]
        [string]$DomainName
    )
    
    Write-Host "`n  Setting permissions on: $FolderPath" -ForegroundColor Cyan
    
    if (-not (Test-Path $FolderPath)) {
        Write-Host "    Folder does not exist: $FolderPath" -ForegroundColor Red
        return
    }
    
    try {
        # Get current ACL
        $acl = Get-Acl -Path $FolderPath
        
        # Disable inheritance and copy existing permissions
        $acl.SetAccessRuleProtection($true, $false)
        
        # Remove all existing rules
        $acl.Access | ForEach-Object { $acl.RemoveAccessRule($_) | Out-Null }
        
        # Add SYSTEM full control (always needed)
        $systemRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "NT AUTHORITY\SYSTEM",
            "FullControl",
            "ContainerInherit,ObjectInherit",
            "None",
            "Allow"
        )
        $acl.AddAccessRule($systemRule)
        
        # Add Administrators full control (always needed)
        $adminRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "BUILTIN\Administrators",
            "FullControl",
            "ContainerInherit,ObjectInherit",
            "None",
            "Allow"
        )
        $acl.AddAccessRule($adminRule)
        
        # Add configured permissions
        foreach ($perm in $PermissionConfig) {
            $identity = "$DomainName\$($perm.group)"
            
            # Map permission types to NTFS rights
            $fileSystemRights = switch ($perm.rights) {
                { $_ -contains "FullControl" } { "FullControl"; break }
                { $_ -contains "Delete" } { "Modify"; break }
                { $_ -contains "Modify" -or $_ -contains "Write" } { "Modify"; break }
                { $_ -contains "Read" } { "ReadAndExecute"; break }
                default { "Read" }
            }
            
            $inheritanceFlags = if ($perm.applyToChildren) {
                "ContainerInherit,ObjectInherit"
            } else {
                "None"
            }
            
            $accessRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
                $identity,
                $fileSystemRights,
                $inheritanceFlags,
                "None",
                "Allow"
            )
            
            $acl.AddAccessRule($accessRule)
            Write-Host "    Added permission: $identity -> $fileSystemRights" -ForegroundColor Green
        }
        
        # Apply the ACL
        if ($PSCmdlet.ShouldProcess($FolderPath, "Apply NTFS permissions")) {
            Set-Acl -Path $FolderPath -AclObject $acl
            Write-Host "    Permissions applied successfully" -ForegroundColor Green
        }
        
    } catch {
        Write-Host "    Error setting permissions: $_" -ForegroundColor Red
    }
}

# Main execution
Write-Host "`n========================================" -ForegroundColor Yellow
Write-Host "SERVER AD & FILE PERMISSIONS CONFIGURATION" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow

if (-not $Force -and -not $WhatIf) {
    $confirmation = Read-Host "`nThis will create/update AD objects and file permissions. Continue? (yes/no)"
    if ($confirmation -ne "yes") {
        Write-Host "Operation cancelled" -ForegroundColor Yellow
        exit 0
    }
}

# Step 1: Create/Update AD Groups
Write-Host "`n[1/4] Creating/Updating Active Directory Groups..." -ForegroundColor Yellow
$createdGroups = @()

foreach ($group in $config.groups) {
    $groupName = Set-ADGroupFromConfig -GroupConfig $group
    if ($groupName) {
        $createdGroups += $groupName
    }
}

Write-Host "`nGroup creation/update complete. Processed $($createdGroups.Count) groups" -ForegroundColor Green

# Step 2: Create/Update AD Users
Write-Host "`n[2/4] Creating/Updating Active Directory Users..." -ForegroundColor Yellow

foreach ($user in $config.users) {
    Set-ADUserFromConfig -UserConfig $user -DefaultPassword $config.domain.defaultPassword
}

Write-Host "`nUser creation/update complete" -ForegroundColor Green

# Step 3: Create folder structure
Write-Host "`n[3/4] Creating File Server Folder Structure..." -ForegroundColor Yellow

$basePath = $config.fileServerConfiguration.basePath

if ($CreateFolders) {
    if (-not (Test-Path $basePath)) {
        if ($PSCmdlet.ShouldProcess($basePath, "Create base folder")) {
            New-Item -ItemType Directory -Path $basePath -Force | Out-Null
            Write-Host "  Created base folder: $basePath" -ForegroundColor Green
        }
    }
    
    foreach ($folder in $config.fileServerConfiguration.folders) {
        $folderPath = Join-Path $basePath $folder.path
        
        if (-not (Test-Path $folderPath)) {
            if ($PSCmdlet.ShouldProcess($folderPath, "Create folder")) {
                New-Item -ItemType Directory -Path $folderPath -Force | Out-Null
                Write-Host "  Created folder: $($folder.path)" -ForegroundColor Green
            }
        } else {
            Write-Host "  Folder exists: $($folder.path)" -ForegroundColor Gray
        }
    }
} else {
    Write-Host "  Skipping folder creation (use -CreateFolders to create)" -ForegroundColor Yellow
}

# Step 4: Apply NTFS Permissions
Write-Host "`n[4/4] Applying NTFS Permissions..." -ForegroundColor Yellow

$domainNetBIOSName = $domain.NetBIOSName

foreach ($folder in $config.fileServerConfiguration.folders) {
    $folderPath = Join-Path $basePath $folder.path
    
    if (Test-Path $folderPath) {
        Set-FolderPermissions -FolderPath $folderPath `
            -PermissionConfig $folder.permissions `
            -DomainName $domainNetBIOSName
    } else {
        Write-Host "`n  Skipping permissions for non-existent folder: $folderPath" -ForegroundColor Yellow
    }
}

# Set restrictive permissions on base path (AdminIT only)
Write-Host "`n  Setting restrictive permissions on base path..." -ForegroundColor Cyan
if (Test-Path $basePath) {
    try {
        $acl = Get-Acl -Path $basePath
        $acl.SetAccessRuleProtection($true, $false)
        $acl.Access | ForEach-Object { $acl.RemoveAccessRule($_) | Out-Null }
        
        # SYSTEM
        $systemRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "NT AUTHORITY\SYSTEM", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow"
        )
        $acl.AddAccessRule($systemRule)
        
        # Administrators
        $adminRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "BUILTIN\Administrators", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow"
        )
        $acl.AddAccessRule($adminRule)
        
        # AdminIT group
        $adminITRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "$domainNetBIOSName\AdminIT", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow"
        )
        $acl.AddAccessRule($adminITRule)
        
        if ($PSCmdlet.ShouldProcess($basePath, "Apply restrictive base permissions")) {
            Set-Acl -Path $basePath -AclObject $acl
            Write-Host "    Base path secured - Only AdminIT has access" -ForegroundColor Green
        }
    } catch {
        Write-Host "    Error setting base path permissions: $_" -ForegroundColor Red
    }
}

# Summary
Write-Host "`n========================================" -ForegroundColor Yellow
Write-Host "CONFIGURATION COMPLETE" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "Groups processed: $($config.groups.Count)" -ForegroundColor White
Write-Host "Users processed: $($config.users.Count)" -ForegroundColor White
Write-Host "Folders configured: $($config.fileServerConfiguration.folders.Count)" -ForegroundColor White
Write-Host "`nNext Steps:" -ForegroundColor Cyan
Write-Host "1. Test user login and group memberships" -ForegroundColor White
Write-Host "2. Verify file access permissions" -ForegroundColor White
Write-Host "3. Configure Group Policy Objects (GPOs) based on group policy templates" -ForegroundColor White
Write-Host "4. Set up file server sharing (SMB shares)" -ForegroundColor White
Write-Host "5. Enable audit logging for file access" -ForegroundColor White
Write-Host "`nSecurity Notes:" -ForegroundColor Yellow
Write-Host "- All unspecified folders default to AdminIT-only access" -ForegroundColor White
Write-Host "- Review password policy in configuration" -ForegroundColor White
Write-Host "- Consider implementing MFA for administrative accounts" -ForegroundColor White
Write-Host "========================================`n" -ForegroundColor Yellow
