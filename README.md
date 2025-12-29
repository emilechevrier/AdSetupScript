# Active Directory Setup Scripts

On-premises Active Directory configuration and management toolkit for controlgmc.com domain.

## Overview

This toolkit provides a complete solution for:
- **Unified Configuration**: JSON files control AD users, groups, and file server permissions
- **File Server Permissions**: Automated NTFS permission management with inheritance and drive restrictions
- **Group Policy Management**: Restrict user capabilities based on roles
- **Docker Testing**: Test environment to validate configuration before production deployment

## 📁 Project Structure

```
ADSetupScript/
├── ConfigurationFile/
│   ├── ADConfiguration.json          # Main AD configuration (users, groups, GPO)
│   └── FileAccessConfiguration.json  # File server permissions & drive restrictions
├── Documentation/
│   ├── DocumentationOnly.json        # Historical info (DO NOT apply)
│   └── Duplicate informations/       # Legacy documentation
├── Configure-ServerAD.ps1            # Creates AD users, groups, and applies permissions
├── Configure-GroupPolicies.ps1       # Creates Group Policy Objects
├── Test-Environment.ps1              # Automated testing suite
├── Test-FileAccess.ps1               # File permission validation
├── Dockerfile                         # Docker container for testing
├── docker-compose.yml                # Multi-container test environment
├── TESTING_GUIDE.md                  # Complete testing documentation
└── README.md                          # This file
```

## 🔧 Prerequisites

### For Production Deployment
- **Windows Server 2025/2022/2019** (Domain Controller)
- **Active Directory PowerShell module**
- **GroupPolicy PowerShell module** (for GPO management)
- **Domain Administrator credentials**
- **File Server** with D:\SharedData available

### For Docker Testing (Recommended)
- **Windows 10/11 Pro or Windows Server** with Docker Desktop
- **Docker Desktop** configured for Windows containers
- **8GB+ RAM** available for containers
- **Administrator privileges** on host machine

## 📝 Configuration Files

### ADConfiguration.json
Main Active Directory configuration:
- **Domain**: controlgmc.com (NetBIOS: CONTROLGMC)
- **Permission Groups** (6): AdminControl, FullAccess, Contributor, ReadWrite, ReadOnly, ITSupport
- **User Groups** (13): AdminIT, IT, Management, Accounting, Sellers, HR, Engineering, ProductionManagement, Machinist, Buyer, Employee, Shop, Director
- **Users** (43): All employee accounts with group assignments
- **Group Policy Templates** (9): User restrictions based on roles
- **Security Policies**: Password, lockout, Kerberos, audit policies

### FileAccessConfiguration.json
File server access management:
- **Base Path**: D:\SharedData
- **Drive Restrictions**:
  - **AdminIT**: Full access to all drives
  - **IT**: Read-only access to all drives (for support)
  - **All others**: DENY ALL access to C:, E:, F:, G:, H: (only D:\SharedData accessible)
- **Root Folder Creation**: Only AdminIT and Director can create folders at root level
- **Inheritance**: Automatic inheritance from parent folders
- **Folders** (10): Accounting, Sales, HR, Management, Engineering, IT, Production, Purchasing, Public, Drawings
  - Each folder has explicit user group permissions
  - canCreateFolders and canCreateFiles flags for granular control

### DocumentationOnly.json (DO NOT APPLY)
Historical documentation only:
- Removed permissions (PreWindows2000, Everyone, SBSFolderOperators)
- Not recommended permissions (PrintOperators, AccountOperators)
- **Important**: This file is informational only, do NOT apply these permissions

## 🚀 Quick Start

### 1. Edit Configuration Files

**ADConfiguration.json**:
```powershell
notepad ConfigurationFile\ADConfiguration.json
```
- Verify domain: controlgmc.com
- Update user accounts (add/remove users)
- Modify group assignments
- Review security policies

**FileAccessConfiguration.json**:
```powershell
notepad ConfigurationFile\FileAccessConfiguration.json
```
- Confirm base path: D:\SharedData
- Review folder permissions
- Verify drive restrictions (only D: accessible)
- Check root creation rules (AdminIT, Director only)

### 2. Test in Docker (Recommended)

```powershell
# Build test environment
docker build -t ad-test-env .

# Run container
docker run -it --name ad-test `
  -v ${PWD}/ConfigurationFile:C:/Config `
  -v ${PWD}:C:/Scripts `
  ad-test-env

# Inside container - install AD
C:\Scripts\Test-Environment.ps1 -InstallAD

# Wait for restart, reconnect, then test
docker exec -it ad-test powershell
C:\Scripts\Test-Environment.ps1 -FullTest
```

See [TESTING_GUIDE.md](TESTING_GUIDE.md) for detailed testing instructions.

### 3. Deploy to Production

```powershell
# Preview changes
.\Configure-ServerAD.ps1 -WhatIf

# Apply to production server
.\Configure-ServerAD.ps1 -CreateFolders

# Configure Group Policies
.\Configure-GroupPolicies.ps1
```

## 🔐 Security Model

### Permission Groups
| Group | Read | Create | Modify | Delete | Permissions |
|-------|------|--------|--------|--------|-------------|
| **AdminControl** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **FullAccess** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **Contributor** | ✅ | ✅ | ✅ | ❌ | ❌ |
| **ReadWrite** | ✅ | ✅ | ✅ | ❌ | ❌ |
| **ReadOnly** | ✅ | ❌ | ❌ | ❌ | ❌ |
| **ITSupport** | ✅ | ✅ | ✅ | ❌ | + Reset passwords |

### Drive Access Restrictions
- **AdminIT**: Full Control on all drives (C:, D:, E:, etc.)
- **IT**: Read Only on all drives (for support purposes)
- **All other users**: DENY ALL - zero access to any drive except D:\SharedData

### Root Folder Creation
- **Allowed**: AdminIT, Director
- **Denied**: All other groups
- Users can create folders/files within existing folders where they have permissions

### Folder-Level Permissions
Each of the 10 folders has explicit access control:
- If a group is NOT listed in userGroupPermissions, they have ZERO access
- canCreateFolders and canCreateFiles control creation rights independently
- Inheritance: New files/folders automatically inherit permissions from parent

## 📊 Folder Access Matrix

| Folder | AdminIT | IT | Director | Management | Accounting | Sellers | HR | Engineering | ProductionManagement | Machinist | Buyer | Shop | Employee |
|--------|---------|-------|----------|------------|------------|---------|-----|-------------|----------------------|-----------|-------|------|----------|
| **Accounting** | Full | - | Full | Read | Full | - | - | - | - | - | - | - | - |
| **Sales** | Full | - | Full | Read | - | Full | - | Full | - | - | Full | - | - |
| **HR** | Full | - | Full | - | - | - | Full | - | - | - | - | - | - |
| **Management** | Full | - | Read | Full | - | - | - | - | - | - | - | - | - |
| **Engineering** | Full | - | Full | Read | - | Full | - | Full | - | - | Read | - | - |
| **IT** | Full | Full | - | - | - | - | - | - | - | - | - | - | - |
| **Production** | Full | - | Full | Read | - | - | - | Read | Full | Files | - | - | - |
| **Purchasing** | Full | - | Full | Read | - | Full | - | - | - | - | Full | - | - |
| **Public** | Full | - | - | Create | - | - | - | - | - | - | - | - | Read |
| **Drawings** | Full | - | Full | - | - | Read | - | Full | Read | Read | Read | Read | - |

**Legend**: Full = FullAccess, Read = ReadOnly, Files = Can create files only, Create = Contributor

## 📖 Common Tasks

### Add New User

1. Edit ADConfiguration.json:
```json
{
  "username": "new.user",
  "firstName": "First",
  "lastName": "Last",
  "email": "new.user@controlgmc.com",
  "groups": ["Employee", "Accounting"],
  "enabled": true
}
```

2. Redeploy:
```powershell
.\Configure-ServerAD.ps1
```

### Add User to Group

```powershell
Add-ADGroupMember -Identity "Director" -Members "foresta"
```

### Modify Folder Permissions

1. Edit FileAccessConfiguration.json
2. Update userGroupPermissions for the folder
3. Redeploy:
```powershell
.\Configure-ServerAD.ps1
```

### Test Permissions

```powershell
# Run automated tests
.\Test-Environment.ps1 -FullTest

# Test specific folder
.\Test-FileAccess.ps1 -Detailed

# Check ACL
Get-Acl "D:\SharedData\Accounting" | Format-Table IdentityReference, FileSystemRights
```

## 🆘 Troubleshooting

### Module Not Found
```powershell
# Install Active Directory module
Install-WindowsFeature RSAT-AD-PowerShell

# Install Group Policy module
Install-WindowsFeature GPMC
```

### Permission Denied
- Ensure running as Administrator
- Verify Domain Admin credentials
- Check UAC settings

### GPO Not Applying
```powershell
# On client machine
gpupdate /force
gpresult /r

# Check GPO status
Get-GPO -All | Format-Table DisplayName, GpoStatus
```

### User Can't Access Folder
```powershell
# Check group membership
Get-ADUser -Identity "username" -Properties MemberOf | Select-Object -ExpandProperty MemberOf

# Check folder permissions
Get-Acl "D:\SharedData\FolderName" | Format-List

# Verify user is in correct group in FileAccessConfiguration.json
```

## 🔄 Maintenance

### Regular Tasks
- **Weekly**: Review new user access requests
- **Monthly**: Audit group memberships
- **Quarterly**: Review GPO settings
- **Annually**: Full security audit

### Backup Before Changes
```powershell
# Export users
Get-ADUser -Filter * | Export-Csv users_backup.csv

# Export groups
Get-ADGroup -Filter * | Export-Csv groups_backup.csv

# Backup GPOs
Backup-GPO -All -Path C:\GPOBackup
```

## ⚠️ Important Notes

1. **Never apply DocumentationOnly.json** - it's informational only
2. **Test with Docker first** before production deployment
3. **Change default password** immediately after deployment
4. **ConfigurationFile is git-ignored** (contains sensitive data)
5. **Only AdminIT and Director** can create root-level folders
6. **All drives except D: are restricted** for regular users

## 📚 Additional Resources

- **Testing Guide**: [TESTING_GUIDE.md](TESTING_GUIDE.md) - Complete Docker testing instructions
- **Documentation Folder**: [Documentation/](Documentation/) - Historical info and legacy docs

## 🎯 Deployment Workflow

```
1. Edit Configuration Files    → ADConfiguration.json & FileAccessConfiguration.json
   ↓
2. Test in Docker              → Validate configuration works
   ↓
3. Deploy to Production        → Configure-ServerAD.ps1
   ↓
4. Apply Group Policies        → Configure-GroupPolicies.ps1
   ↓
5. Test & Verify              → Test-Environment.ps1 -FullTest
   ↓
6. Monitor & Maintain         → Regular audits and updates
```

---

**Domain**: controlgmc.com  
**Version**: 2.0  
**Last Updated**: December 22, 2025  
**Environment**: On-Premises Active Directory Only
