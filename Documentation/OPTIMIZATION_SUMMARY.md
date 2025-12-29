# Server Permission Optimization - December 22, 2025

## Overview

Optimized ADConfiguration.json for **server environment** with clear separation between IT administrators and IT support staff. Removed legacy permissions and insecure configurations.

---

## Key Changes

### 1. Computer Permissions - Server Focused

**Before**: Mixed workstation/server permissions with unclear roles  
**After**: Clear IT vs AdminIT separation optimized for servers

#### AdminIT (IT Administrators)
- **GenericAll**: Complete server control
- **CreateChild, Self, WriteProperty, Delete, GenericRead, WriteDacl, WriteOwner**: Full domain rights
- ❌ **Removed ExtendedRight**: Not needed for standard server administration
- **Use Cases**: Server installation, domain management, ACL changes, ownership

#### IT (IT Support Team)  
- **ReadProperty, WriteProperty**: Read/write server properties
- **GenericRead**: Read server information
- **ExtendedRight**: Password reset, change password, account unlock
- ❌ **No CreateChild, DeleteChild**: Cannot create/delete objects
- ❌ **No WriteDacl, WriteOwner**: Cannot change permissions
- **Use Cases**: Troubleshooting, user password resets, account unlocks, basic server monitoring

**ExtendedRight Clarification**:
- **For IT Support**: Includes "Reset Password", "Change Password", "Account Restrictions (unlock)" 
- **Purpose**: Allows helpdesk to manage user accounts without full admin rights
- **Security**: Limited to user account operations, cannot modify permissions or system settings

---

### 2. Standalone Permissions - Organized by Function

Reorganized from flat list to functional groups:

#### System Accounts (Required)
- **NT AUTHORITY\SELF**: Computer self-management
- **NT AUTHORITY\SYSTEM**: OS operations (servers only - not workstations)
- **NT AUTHORITY\Authenticated Users**: Domain user read access

#### Domain Controllers (AdminIT Managed)
- **NT AUTHORITY\ENTERPRISE DOMAIN CONTROLLERS**: DC replication
- **CONTROLGMC\Enterprise Admins**: Forest-level administration

#### Infrastructure Services (Optional)
- **Cert Publishers**: PKI/Certificate Services only
- **Windows Authorization Access Group**: Authorization Manager only

#### Legacy to Remove (Marked for Deletion)
- ❌ **Everyone**: ExtendedRight - CRITICAL SECURITY RISK
- ❌ **SBS Folder Operators**: Small Business Server EOL
- ❌ **Exchange Enterprise Servers**: Verify then remove (if migrated to O365)
- ❌ **Pre-Windows 2000 Compatible Access**: REMOVED COMPLETELY

#### Not Recommended for Servers
- **Print Operators**: Print servers only
- **Account Operators**: Use role-based groups instead

---

### 3. Removed Pre-Windows 2000 Permissions

**Complete removal** from configuration:

**Before**: 
- 1,092 duplicate entries across 84 computers
- Security risk for modern environments
- Only needed for Windows NT/9x clients (obsolete)

**After**:
- ✅ Completely removed from `standalonePermissions`
- ✅ Marked as HIGH priority in cleanup recommendations
- ✅ Verification script provided

**Impact**: Eliminates 1,092 unnecessary permission entries

---

### 4. Removed Administrator User Account

**Security Best Practice**: Never use default "Administrator" account

**Before**:
```json
{
  "username": "Administrator",
  "groups": ["AdminIT"],
  "enabled": true
}
```

**After**: ✅ **REMOVED**

**Reasons**:
- Well-known account name = security vulnerability
- Target for brute-force attacks
- Better practice: Use named admin accounts (e.g., "adminited", "chevriere")
- Audit trail: Individual accounts show who made changes
- Compliance: Most frameworks require individual accountability

**Replacement**: Use existing AdminIT users:
- adminited
- adminautomate  
- service_iam_ited
- chevriere
- (28 total AdminIT users with proper names)

---

### 5. Updated User Counts

**Before**: 47 users (including Administrator)  
**After**: 46 users (Administrator removed)

**Group Distribution**:
- **AdminIT**: 28 users (full server control)
- **IT**: 6 users (support staff - viaur, luminet, supportited, IWAM_SERVER, SBS_STS_Worker, + others)
- **Sellers**: 5 users
- **Management**: 3 users
- **Employee**: 14 users
- **Machinist**: 2 users
- **ProductionManagement**: 1 user

---

## Updated Cleanup Recommendations

These priorities remain but with optimized permissions as baseline:

### CRITICAL
1. ✅ **Remove Everyone ExtendedRight** (84 computers)

### HIGH  
2. ✅ **Remove Pre-Windows 2000 Access** (1,092 duplicates) - Now removed from config
3. **Domain Admins duplicates** (546 entries) - Consolidate
4. **Exchange permissions** (504 entries) - Verify/remove if unused
5. **Missing AD groups** (Accounting, HR, Engineering, Buyer)
6. **AdminIT membership review** (28 users) - Separate true admins from managers

### MEDIUM
7. **NT AUTHORITY\SELF** (168 duplicates) - Monitor
8. **ENTERPRISE DOMAIN CONTROLLERS** (168 duplicates) - Monitor
9. **SBS Folder Operators** (168 entries) - Remove (marked in config)
10. **Domain Power Users** (168 entries) - Review/remove
11. **Individual user permissions** (5 users) - Migrate to groups

---

## Implementation Steps

### 1. Review Current AdminIT Members

```powershell
$config = Get-Content "ConfigurationFile\ADConfiguration.json" -Raw | ConvertFrom-Json
$adminIT = $config.users | Where-Object { $_.groups -contains "AdminIT" }
Write-Host "AdminIT Members: $($adminIT.Count)" -ForegroundColor Yellow
$adminIT | Select-Object username, firstName, lastName, email | Format-Table
```

**Action**: Identify true IT administrators vs department managers in AdminIT

### 2. Verify Administrator Account Not Used

```powershell
# Disable default Administrator account (security best practice)
Disable-ADAccount -Identity "Administrator"

# Verify it's disabled
Get-ADUser -Identity "Administrator" | Select-Object Enabled, LastLogonDate
```

### 3. Remove Pre-Windows 2000 Permissions

```powershell
# Verify current state
Get-ADComputer -Filter * | ForEach-Object { 
    Get-Acl "AD:\$($_.DistinguishedName)" | 
    Select-Object -ExpandProperty Access | 
    Where-Object { $_.IdentityReference -match 'Pre-Windows 2000' } 
} | Measure-Object

# Remove if found (1,092 entries expected)
Get-ADComputer -Filter * | ForEach-Object { 
    $acl = Get-Acl "AD:\$($_.DistinguishedName)"
    $acl.Access | Where-Object { $_.IdentityReference -match 'Pre-Windows 2000' } | ForEach-Object { 
        $acl.RemoveAccessRule($_) 
    }
    Set-Acl -Path "AD:\$($_.DistinguishedName)" -AclObject $acl 
}
```

### 4. Apply Optimized Permissions

```powershell
# Deploy using optimized configuration
cd C:\Users\chevriere\Documents\ADSetupScript
.\Configure-ServerAD.ps1 -ConfigPath "ConfigurationFile\ADConfiguration.json"
```

### 5. Regenerate Reports

```powershell
cd ConfigurationFile\Graphic
powershell -ExecutionPolicy Bypass -File .\Generate-PermissionGraphics.ps1
powershell -ExecutionPolicy Bypass -File .\Generate-AccessControlReport.ps1
```

---

## Security Improvements

### Before Optimization
- ❌ Everyone has ExtendedRight (84 computers)
- ❌ Pre-Windows 2000 Access (1,092 duplicates)
- ❌ Administrator account enabled and in use
- ❌ Unclear IT vs AdminIT permissions
- ❌ ExtendedRight purpose undefined

### After Optimization
- ✅ Everyone ExtendedRight marked for removal (CRITICAL)
- ✅ Pre-Windows 2000 removed from configuration
- ✅ Administrator account removed from user list
- ✅ Clear IT (support) vs AdminIT (full admin) separation
- ✅ ExtendedRight documented (password resets, unlocks)
- ✅ Server-focused permissions (not workstation)
- ✅ Organized standalone permissions by function

---

## Permission Matrix

| Role | GenericAll | WriteDacl | WriteOwner | Delete | WriteProperty | ReadProperty | ExtendedRight |
|------|------------|-----------|------------|--------|---------------|--------------|---------------|
| **AdminIT** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ (not needed) |
| **IT Support** | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ (password reset only) |
| **Management** | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ (folders only) | ❌ |
| **Employee** | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ (limited) | ❌ |

---

## Extended Rights Explained

**ExtendedRight** is an Active Directory permission that includes various special operations:

### For IT Support (Helpdesk)
- **Reset Password**: Reset user passwords without knowing old password
- **Change Password**: Allow users to change their own passwords
- **Account Restrictions**: Unlock locked accounts, enable disabled accounts

### Other ExtendedRights (AdminIT only)
- **Send As / Receive As**: Email delegation (if Exchange)
- **Replicate Directory Changes**: DC replication
- **Manage Replication Topology**: DC management
- **Create/Delete Child Objects**: Domain object management

**Why IT Support Needs This**:
- Users forget passwords → IT resets them
- Accounts lock after failed login attempts → IT unlocks them
- Users join company → IT enables accounts
- **Without WriteDacl/WriteOwner**: IT cannot change security or take ownership

**Why AdminIT Doesn't Need ExtendedRight Explicitly**:
- **GenericAll includes all extended rights** already
- Specifying ExtendedRight separately is redundant
- Cleaner permission model: GenericAll = full control

---

## Verification Checklist

After applying optimizations:

- [ ] Administrator account disabled or removed from AD
- [ ] Pre-Windows 2000 Compatible Access permissions removed (verify with script)
- [ ] Everyone ExtendedRight removed from all 84 computers
- [ ] IT support can reset passwords (test with non-admin IT account)
- [ ] IT support cannot change ACLs (test with non-admin IT account)
- [ ] AdminIT has full server control
- [ ] Documentation updated (this file in Documentation/)
- [ ] Reports regenerated showing new permission structure
- [ ] Cleanup recommendations reviewed
- [ ] 28 AdminIT users reviewed - true admins vs managers separated

---

## Configuration Backup

Before applying changes:

```powershell
# Backup current configuration
Copy-Item "ConfigurationFile\ADConfiguration.json" "ConfigurationFile\ADConfiguration.json.backup_$(Get-Date -Format 'yyyy-MM-dd_HHmmss')"

# Backup current AD permissions (sample servers)
$servers = Get-ADComputer -Filter {Name -like "*SERVER*"} -Properties *
$servers | ForEach-Object {
    $acl = Get-Acl "AD:\$($_.DistinguishedName)"
    $acl | Export-Clixml "Backup_ACL_$($_.Name)_$(Get-Date -Format 'yyyy-MM-dd').xml"
}
```

---

## Questions?

**Where are the optimized permissions defined?**  
→ [ADConfiguration.json](../ConfigurationFile/ADConfiguration.json) - sections: `computerPermissions` and `standalonePermissions`

**How do I test IT support permissions?**  
→ Log in with an IT account (not AdminIT) and try: Reset password (should work), Change ACL (should fail)

**What if I need Pre-Windows 2000 compatibility?**  
→ You don't. Modern Windows (2000+) doesn't need this group. Only keep if you have Windows NT/9x clients (extremely unlikely)

**Should I delete Administrator account from AD?**  
→ Disable it (security best practice). Don't delete in case of emergency recovery. Rename it to something obscure.

**How many users should be in AdminIT?**  
→ As few as possible. Review the 28 current members - many may be department managers who don't need full admin rights.

---

**Optimization completed**: December 22, 2025  
**Optimized by**: IT Department  
**Reason**: Server security hardening and clear role separation  
**Status**: Ready for deployment

