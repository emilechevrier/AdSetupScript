<#
.SYNOPSIS
    Creates Group Policy Objects (GPOs) based on configuration file

.DESCRIPTION
    This script creates and configures GPOs to restrict user capabilities based on their group membership
    Implements policies for software installation, control panel access, and other restrictions

.PARAMETER ConfigFilePath
    Path to the ADConfiguration.json file

.PARAMETER WhatIf
    Shows what would be changed without making actual changes

.EXAMPLE
    .\Configure-GroupPolicies.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"

.NOTES
    Requires: 
    - GroupPolicy PowerShell module
    - Run as Domain Administrator
    - Windows Server with Group Policy Management installed
#>

[CmdletBinding(SupportsShouldProcess=$true)]
param(
    [Parameter(Mandatory=$false)]
    [string]$ConfigFilePath = ".\ConfigurationFile\ADConfiguration.json",
    
    [Parameter(Mandatory=$false)]
    [switch]$WhatIf
)

#Requires -RunAsAdministrator

# Check for Group Policy module
Write-Host "`nChecking for GroupPolicy module..." -ForegroundColor Cyan
if (-not (Get-Module -ListAvailable -Name GroupPolicy)) {
    Write-Host "GroupPolicy module not found." -ForegroundColor Red
    Write-Host "Please install Group Policy Management feature:" -ForegroundColor Yellow
    Write-Host "  Install-WindowsFeature GPMC" -ForegroundColor White
    exit 1
}

Import-Module GroupPolicy -ErrorAction Stop
Import-Module ActiveDirectory -ErrorAction Stop
Write-Host "Modules loaded successfully" -ForegroundColor Green

# Import configuration
Write-Host "`nLoading configuration from: $ConfigFilePath" -ForegroundColor Cyan
if (-not (Test-Path $ConfigFilePath)) {
    Write-Host "Configuration file not found: $ConfigFilePath" -ForegroundColor Red
    exit 1
}

try {
    $config = Get-Content $ConfigFilePath -Raw | ConvertFrom-Json
    Write-Host "Configuration loaded successfully" -ForegroundColor Green
} catch {
    Write-Host "Failed to load configuration: $_" -ForegroundColor Red
    exit 1
}

# Get domain
try {
    $domain = Get-ADDomain
    Write-Host "Connected to domain: $($domain.DNSRoot)" -ForegroundColor Green
} catch {
    Write-Host "Failed to connect to Active Directory: $_" -ForegroundColor Red
    exit 1
}

Write-Host "`n========================================" -ForegroundColor Yellow
Write-Host "GROUP POLICY CONFIGURATION" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow

# Process each GPO template
foreach ($gpoTemplate in $config.groupPolicyTemplates) {
    $gpoName = $gpoTemplate.name
    
    Write-Host "`nProcessing GPO: $gpoName" -ForegroundColor Cyan
    Write-Host "  Description: $($gpoTemplate.description)" -ForegroundColor White
    Write-Host "  Applicable Groups: $($gpoTemplate.applicableGroups -join ', ')" -ForegroundColor White
    
    try {
        # Check if GPO exists
        $existingGPO = Get-GPO -Name $gpoName -ErrorAction SilentlyContinue
        
        if ($existingGPO) {
            Write-Host "  GPO already exists, updating..." -ForegroundColor Yellow
            $gpo = $existingGPO
        } else {
            if ($PSCmdlet.ShouldProcess($gpoName, "Create GPO")) {
                $gpo = New-GPO -Name $gpoName -Comment $gpoTemplate.description
                Write-Host "  Created new GPO: $gpoName" -ForegroundColor Green
            } else {
                continue
            }
        }
        
        # Configure GPO settings based on template
        $settings = $gpoTemplate.settings
        
        # Software Installation Restriction
        if ($settings.softwareInstallation -eq "Disabled") {
            Write-Host "  Configuring: Block software installation" -ForegroundColor Gray
            # Set registry value to disable Windows Installer for users
            if ($PSCmdlet.ShouldProcess($gpoName, "Disable software installation")) {
                Set-GPRegistryValue -Name $gpoName -Key "HKLM\Software\Policies\Microsoft\Windows\Installer" `
                    -ValueName "DisableMSI" -Type DWord -Value 1 -ErrorAction SilentlyContinue
            }
        }
        
        # Command Prompt Restriction
        if ($settings.commandPrompt -eq "Disabled") {
            Write-Host "  Configuring: Disable Command Prompt" -ForegroundColor Gray
            if ($PSCmdlet.ShouldProcess($gpoName, "Disable command prompt")) {
                Set-GPRegistryValue -Name $gpoName -Key "HKCU\Software\Policies\Microsoft\Windows\System" `
                    -ValueName "DisableCMD" -Type DWord -Value 2 -ErrorAction SilentlyContinue
            }
        }
        
        # PowerShell Restriction
        if ($settings.powerShell -eq "Disabled") {
            Write-Host "  Configuring: Disable PowerShell" -ForegroundColor Gray
            if ($PSCmdlet.ShouldProcess($gpoName, "Disable PowerShell")) {
                Set-GPRegistryValue -Name $gpoName -Key "HKCU\Software\Policies\Microsoft\Windows\PowerShell" `
                    -ValueName "EnableScripts" -Type DWord -Value 0 -ErrorAction SilentlyContinue
            }
        }
        
        # Registry Editing Restriction
        if ($settings.registryEditing -eq "Disabled") {
            Write-Host "  Configuring: Disable Registry Editing" -ForegroundColor Gray
            if ($PSCmdlet.ShouldProcess($gpoName, "Disable registry editing")) {
                Set-GPRegistryValue -Name $gpoName -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" `
                    -ValueName "DisableRegistryTools" -Type DWord -Value 1 -ErrorAction SilentlyContinue
            }
        }
        
        # Control Panel Access
        if ($settings.controlPanelAccess -eq "Limited") {
            Write-Host "  Configuring: Limited Control Panel Access" -ForegroundColor Gray
            if ($PSCmdlet.ShouldProcess($gpoName, "Restrict control panel")) {
                # Hide specific Control Panel items
                Set-GPRegistryValue -Name $gpoName -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" `
                    -ValueName "NoControlPanel" -Type DWord -Value 0 -ErrorAction SilentlyContinue
                
                # Restrict to specific categories
                Set-GPRegistryValue -Name $gpoName -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Programs" `
                    -ValueName "NoProgramsAndFeatures" -Type DWord -Value 1 -ErrorAction SilentlyContinue
            }
        }
        
        # Removable Media Access
        if ($settings.removableMedia -eq "ReadOnly") {
            Write-Host "  Configuring: Read-Only Removable Media" -ForegroundColor Gray
            if ($PSCmdlet.ShouldProcess($gpoName, "Set removable media read-only")) {
                Set-GPRegistryValue -Name $gpoName -Key "HKLM\Software\Policies\Microsoft\Windows\RemovableStorageDevices" `
                    -ValueName "Deny_Write" -Type DWord -Value 1 -ErrorAction SilentlyContinue
            }
        }
        
        # Windows Update Configuration
        if ($settings.windowsUpdate -eq "Automatic") {
            Write-Host "  Configuring: Automatic Windows Updates" -ForegroundColor Gray
            if ($PSCmdlet.ShouldProcess($gpoName, "Configure automatic updates")) {
                Set-GPRegistryValue -Name $gpoName -Key "HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" `
                    -ValueName "AUOptions" -Type DWord -Value 4 -ErrorAction SilentlyContinue
                Set-GPRegistryValue -Name $gpoName -Key "HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" `
                    -ValueName "NoAutoUpdate" -Type DWord -Value 0 -ErrorAction SilentlyContinue
            }
        }
        
        # Link GPO to groups
        Write-Host "  Linking GPO to applicable groups..." -ForegroundColor Cyan
        
        foreach ($groupName in $gpoTemplate.applicableGroups) {
            try {
                $group = Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction Stop
                
                # Note: GPO linking typically requires creating an OU structure
                # This is a simplified example
                Write-Host "    Group: $groupName - Manual linking required to appropriate OU" -ForegroundColor Yellow
                
            } catch {
                Write-Host "    Warning: Group not found: $groupName" -ForegroundColor Yellow
            }
        }
        
        Write-Host "  GPO configuration complete for: $gpoName" -ForegroundColor Green
        
    } catch {
        Write-Host "  Error configuring GPO $gpoName : $_" -ForegroundColor Red
    }
}

# Summary and recommendations
Write-Host "`n========================================" -ForegroundColor Yellow
Write-Host "GROUP POLICY CONFIGURATION COMPLETE" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "`nManual Steps Required:" -ForegroundColor Cyan
Write-Host "1. Create Organizational Units (OUs) for each department/group" -ForegroundColor White
Write-Host "2. Link GPOs to appropriate OUs using Group Policy Management Console" -ForegroundColor White
Write-Host "3. Set security filtering on GPOs to apply only to specific groups" -ForegroundColor White
Write-Host "4. Test GPO application on test users before production rollout" -ForegroundColor White
Write-Host "5. Run 'gpupdate /force' on client machines to apply policies" -ForegroundColor White
Write-Host "`nRecommended OU Structure:" -ForegroundColor Cyan
Write-Host "  Domain Root" -ForegroundColor White
Write-Host "  ├─ Departments" -ForegroundColor White
Write-Host "  │  ├─ Accounting" -ForegroundColor White
Write-Host "  │  ├─ Sales" -ForegroundColor White
Write-Host "  │  ├─ HR" -ForegroundColor White
Write-Host "  │  ├─ Engineering" -ForegroundColor White
Write-Host "  │  ├─ Production" -ForegroundColor White
Write-Host "  │  └─ IT" -ForegroundColor White
Write-Host "  ├─ Computers" -ForegroundColor White
Write-Host "  └─ Servers" -ForegroundColor White
Write-Host "`nGPO Linking Example (PowerShell):" -ForegroundColor Cyan
Write-Host "  New-GPLink -Name 'Standard User Restrictions' -Target 'OU=Departments,DC=domain,DC=local'" -ForegroundColor Gray
Write-Host "========================================`n" -ForegroundColor Yellow
