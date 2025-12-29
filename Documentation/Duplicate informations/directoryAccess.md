# Active Directory Server Access Analysis
**Generated:** December 22, 2025  
**Domain:** CONTROLGMC.local  
**Analysis Source:** Active Directory Computer Permissions Audit

---

## Executive Summary

This document provides a comprehensive analysis of directory and server access permissions across the CONTROLGMC Active Directory environment. The analysis identifies **4,458 total permission entries** across **84 computer objects**, with **756 duplicate permission types** and **2,688 individual duplicate entries**.

### Critical Findings
- ⚠️ **HIGH RISK:** 84 computers have "Everyone" group with ExtendedRight permissions
- ⚠️ **HIGH RISK:** Pre-Windows 2000 Compatible Access group has 1,176 permission entries (legacy security)
- ⚠️ **MEDIUM RISK:** 672 Exchange Enterprise Servers permissions (verify if Exchange still in use)
- ⚠️ **MEDIUM RISK:** 168 SBS Folder Operators permissions (Small Business Server legacy)

---

## 1. Server Infrastructure Overview

### 1.1 Domain Controllers
- **SERVER** - Primary Domain Controller
- **TMPDC1** - Test/Temporary Domain Controller

### 1.2 Server Computers
| Computer Name | Type | Purpose |
|--------------|------|---------|
| SERVER | Domain Controller | Primary AD server |
| TMPDC1 | Domain Controller | Secondary/Test DC |
| SERVICE | Application Server | Service hosting |
| SERVICE2 | Application Server | Secondary services |
| GMCHV1 | Virtual Host | Virtualization server |

### 1.3 Workstation Categories

#### Engineering Workstations (DP-ING-*)
- DP-ING-M1, DP-ING-M2, DP-ING-M3, DP-ING-M4, DP-ING-M5
- DP-ING-E1
- **Access Pattern:** Engineering department resources

#### Production Workstations (DP-PROD-*)
- DP-PROD-1, DP-PROD-2, DP-PROD-3, DP-PROD-4
- **Access Pattern:** Production floor systems

#### Shared Resources (DP-PARTAGE-*)
- DP-PARTAGE-1, DP-PARTAGE-2, DP-PARTAGE-3
- **Access Pattern:** Shared departmental resources

#### CNC/Machinist Workstations
- DP-MASTERCAM-1, DP-MASTERCAM-2
- MASTERCAM-4
- DP-MASTERCAM1
- MILLING_510C
- **Access Pattern:** CAM software and CNC programming
- **Exposure:** Manufacturing design files and NC programs

#### Office Workstations
- DP-ACCOUNTING-1
- DP-ACHATS (Purchasing)
- DP-VISUALIZE
- DP-SALLE-CONF (Conference room)
- DP-ATELIER-1, DP-ATELIER-2 (Workshop)

---

## 2. Access Control Analysis by Identity

### 2.1 System-Level Access (Highest Permissions)

#### BUILTIN\Administrators (84 entries)
- **Rights:** CreateChild, Self, WriteProperty, ExtendedRight, Delete, GenericRead, WriteDacl, WriteOwner
- **Scope:** All computers
- **Inheritance:** All
- **Status:** ✅ Normal - Required for system administration

#### CONTROLGMC\Domain Admins (630 entries)
- **Rights:** GenericAll, WriteProperty (multiple), Self
- **Scope:** All domain computers
- **Inheritance:** None, All, Descendents
- **Duplicate Count:** Multiple WriteProperty entries per computer (5-7 duplicates)
- **Status:** ⚠️ Excessive duplicates - Cleanup recommended
- **Members:**
  - Administrator, foresta, viaur, ouspenskif
  - chagnong, Vansterthemr, birisd, beaudryc
  - dubec, berkovitsd, zarkovas, serviceaccount
  - dobindad, avilap, solanoe, tremblayd
  - st-yvesb, royk, Whilbyd, quintinoo
  - Mondorm, adminited, adminautomate
  - chagnond, monited, service_iam_ited
  - deguirej, chevriere

#### CONTROLGMC\Enterprise Admins (84 entries)
- **Rights:** GenericAll
- **Scope:** All computers
- **Inheritance:** All
- **Status:** ✅ Normal - Enterprise-wide administration

### 2.2 Legacy and Compatibility Groups

#### ⚠️ BUILTIN\Pre-Windows 2000 Compatible Access (1,176 entries)
- **Rights:** ReadProperty (multiple), GenericRead, ListChildren
- **Scope:** All computers
- **Inheritance:** Descendents, All
- **Status:** 🔴 HIGH PRIORITY REVIEW
- **Risk:** Legacy group from Windows NT/2000 era
- **Recommendation:** 
  - Verify if needed for any legacy applications
  - If not required, remove these permissions
  - Modern AD does not require this group
  - Represents significant security exposure

#### ⚠️ CONTROLGMC\SBS Folder Operators (168 entries)
- **Rights:** 268435456 (Special permissions), CreateChild, DeleteChild
- **Scope:** All computers
- **Inheritance:** Descendents, All
- **Status:** 🟡 MEDIUM PRIORITY REVIEW
- **Context:** Small Business Server specific group
- **Recommendation:**
  - SBS reached end-of-life in 2013
  - Likely no longer needed
  - Remove if SBS has been migrated

### 2.3 Service and Application Access

#### ⚠️ CONTROLGMC\Exchange Enterprise Servers (672 entries)
- **Rights:** GenericRead, GenericRead + WriteDacl, WriteProperty (multiple), ListChildren
- **Scope:** All computers
- **Inheritance:** Descendents, All
- **Status:** 🔴 HIGH PRIORITY REVIEW
- **Recommendation:**
  - Verify if Exchange Server is still in use
  - If Exchange migrated to Office 365/online, remove these
  - 672 entries is excessive for modern environment
  - Consider security implications if Exchange was decommissioned

#### NT AUTHORITY\SELF (588 entries)
- **Rights:** CreateChild, DeleteChild, ReadProperty, WriteProperty, Self, ExtendedRight
- **Scope:** All computers
- **Inheritance:** None, All
- **Status:** ✅ Normal - Computer self-management rights

#### NT AUTHORITY\SYSTEM (84 entries)
- **Rights:** GenericAll
- **Scope:** All computers
- **Status:** ✅ Normal - Operating system rights

#### NT AUTHORITY\Authenticated Users (84 entries)
- **Rights:** GenericRead
- **Scope:** All computers
- **Status:** ✅ Normal - Authenticated domain users read access

### 2.4 Specific Groups and Permissions

#### 🔴 Everyone (84 entries)
- **Rights:** ExtendedRight
- **Scope:** All computers
- **Inheritance:** None
- **Status:** 🔴 HIGH SECURITY RISK
- **Recommendation:**
  - "Everyone" includes anonymous and guest users
  - ExtendedRight should be restricted to specific groups
  - Review and remove these permissions immediately
  - Replace with authenticated users or specific groups

#### BUILTIN\Print Operators (84 entries)
- **Rights:** CreateChild, DeleteChild
- **Scope:** All computers
- **Status:** ✅ Normal - Printer management

#### BUILTIN\Account Operators (82 entries)
- **Rights:** GenericAll
- **Scope:** Most computers (not all)
- **Status:** 🟡 Review membership
- **Recommendation:** Verify who has Account Operators membership

#### BUILTIN\Windows Authorization Access Group (84 entries)
- **Rights:** ReadProperty
- **Scope:** All computers
- **Status:** ✅ Normal - Windows authorization service

#### CONTROLGMC\Cert Publishers (84 entries)
- **Rights:** ReadProperty, WriteProperty
- **Scope:** All computers
- **Status:** ✅ Normal - Certificate publishing

#### NT AUTHORITY\ENTERPRISE DOMAIN CONTROLLERS (252 entries)
- **Rights:** ReadProperty
- **Scope:** All computers
- **Inheritance:** All, Descendents
- **Status:** ✅ Normal - Domain controller replication

### 2.5 User-Specific Permissions

#### Individual User Access Detected
The following users have direct computer permissions (not via group):

| User | Computer Count | Access Type | Status |
|------|----------------|-------------|--------|
| CONTROLGMC\atelier | 16 entries | Direct permissions | ⚠️ Review - Should use groups |
| CONTROLGMC\chagnong | 8 entries | Direct permissions | ⚠️ Review - Should use groups |
| CONTROLGMC\birisd | 8 entries | Direct permissions | ⚠️ Review - Should use groups |
| CONTROLGMC\viaur | 8 entries | Direct permissions | ⚠️ Review - Should use groups |
| CONTROLGMC\tallm | 8 entries | Direct permissions | ⚠️ Review - Should use groups |

**Recommendation:** Replace individual user permissions with security group membership for easier management.

---

## 3. Organizational Unit Structure

### OU Hierarchy
```
DC=controlgmc,DC=local
├── OU=Domain Controllers
│   └── 1 computer (SERVER)
│
└── OU=MyBusiness (SBS Structure)
    ├── OU=Computers
    │   ├── OU=SBSComputers
    │   └── OU=SBSServers
    │
    ├── OU=Users
    │   └── OU=SBSUsers (6 users)
    │
    ├── OU=Security Groups (11 groups)
    │
    └── OU=Distribution Groups (1 group)
```

### Security Groups in AD (from OU Analysis)
- 11 security groups in "OU=Security Groups"
- 1 distribution group in "OU=Distribution Groups"

---

## 4. File Server Configuration (from ADConfiguration.json)

### Base Path
**D:\SharedData** - Primary shared data repository

### Shared Folders and Permissions

#### 4.1 Financial & Accounting
**Path:** D:\SharedData\Accounting
- **AdminIT:** Full Control
- **Accounting Group:** Read, Write, Modify, Delete
- **Exposure Level:** 🔴 HIGH - Financial records
- **Recommendation:** Enable auditing on all access

#### 4.2 Sales
**Path:** D:\SharedData\Sales
- **AdminIT:** Full Control
- **Sellers Group:** Read, Write, Modify, Delete
- **Management Group:** Read
- **Exposure Level:** 🟡 MEDIUM - Customer data
- **Recommendation:** Implement data loss prevention (DLP)

#### 4.3 Human Resources
**Path:** D:\SharedData\HR
- **AdminIT:** Full Control
- **HR Group:** Read, Write, Modify, Delete
- **Exposure Level:** 🔴 HIGH - Employee sensitive data
- **Recommendation:** Restrict to HR personnel only, enable auditing

#### 4.4 Management
**Path:** D:\SharedData\Management
- **AdminIT:** Full Control
- **Management Group:** Read, Write, Modify, Delete
- **Exposure Level:** 🟡 MEDIUM - Business reports

#### 4.5 Engineering
**Path:** D:\SharedData\Engineering
- **AdminIT:** Full Control
- **Engineering Group:** Read, Write, Modify, Delete
- **Management Group:** Read
- **Exposure Level:** 🟡 MEDIUM - Technical documentation and designs

#### 4.6 IT Department
**Path:** D:\SharedData\IT
- **AdminIT:** Full Control
- **IT Group:** Read, Write, Modify, Delete
- **Exposure Level:** 🔴 HIGH - System configurations and credentials
- **Recommendation:** Encrypt sensitive files, limit access

#### 4.7 Production
**Path:** D:\SharedData\Production
- **AdminIT:** Full Control
- **ProductionManagement Group:** Read, Write, Modify, Delete
- **Machinist Group:** Read, Write, Modify
- **Exposure Level:** 🟡 MEDIUM - Manufacturing data
- **Computers Accessing:** DP-PROD-1, DP-PROD-2, DP-PROD-3, DP-PROD-4

#### 4.8 Purchasing
**Path:** D:\SharedData\Purchasing
- **AdminIT:** Full Control
- **Buyer Group:** Read, Write, Modify, Delete
- **Management Group:** Read
- **Exposure Level:** 🟡 MEDIUM - Vendor and pricing data
- **Computer Access:** DP-ACHATS

#### 4.9 Public
**Path:** D:\SharedData\Public
- **AdminIT:** Full Control
- **Employee Group:** Read
- **Exposure Level:** 🟢 LOW - General shared resources
- **Recommendation:** Monitor for inappropriate content

---

## 5. Computer Access Patterns by Department

### Engineering Department Access
**Computers:** DP-ING-M1 through M5, DP-ING-E1
- Shared folders: Engineering, Public
- CAD/CAM software access
- Technical documentation repositories
- **Sensitive Data:** Product designs, technical specifications

### Production Floor Access
**Computers:** DP-PROD-1 through 4, MasterCAM systems
- Shared folders: Production, Public
- CNC programs and tool paths
- Work orders and scheduling
- **Sensitive Data:** Manufacturing processes, NC programs

### Administrative Access
**Computers:** DP-ACCOUNTING-1, DP-ACHATS
- Shared folders: Accounting, Purchasing, Public
- Financial systems
- Vendor management
- **Sensitive Data:** Financial records, pricing, vendor contracts

### Shared/Conference Resources
**Computers:** DP-PARTAGE-1/2/3, DP-SALLE-CONF
- General shared access
- Multi-user environments
- **Security Concern:** Higher risk due to multiple users

---

## 6. Duplicate Permissions Analysis

### Summary Statistics
- **Total Permission Entries:** 4,458
- **Unique Permission Types:** 756
- **Individual Duplicate Entries:** 2,688 (60.3% of total)
- **Average Duplicates per Type:** 3.6 instances

### Most Common Duplicates

#### Domain Admins WriteProperty (Avg 5-7 per computer)
- **Total Duplicate Entries:** ~420-588
- **Cause:** Multiple ACE entries for same permission
- **Impact:** Database bloat, slow AD queries
- **Recommendation:** Consolidate to single entry per permission type

#### Pre-Windows 2000 Compatible Access ReadProperty (10 per computer)
- **Total Duplicate Entries:** 840+
- **Cause:** Legacy compatibility settings
- **Impact:** Security exposure + performance
- **Recommendation:** Remove if not needed

#### Exchange Enterprise Servers WriteProperty (4 per computer)
- **Total Duplicate Entries:** 336
- **Cause:** Exchange installation artifacts
- **Impact:** Unnecessary if Exchange removed
- **Recommendation:** Clean up if Exchange migrated

### Exported Duplicate Data Files
1. **DuplicatePermissionsSummary.csv** - 756 duplicate permission types
2. **AllDuplicatePermissions.csv** - 2,688 individual duplicate entries

---

## 7. Security Recommendations

### 🔴 CRITICAL (Immediate Action Required)

1. **Remove "Everyone" Group ExtendedRight**
   - **Risk:** Anonymous and guest users have extended AD rights
   - **Impact:** 84 computers affected
   - **Action:** Replace with "Authenticated Users" or specific groups
   - **Script:** Provided in cleanup section

2. **Review Exchange Enterprise Servers Permissions**
   - **Risk:** 672 entries for potentially decommissioned service
   - **Impact:** Unnecessary attack surface
   - **Action:** Verify Exchange status, remove if not in use
   - **Validate:** Check for Exchange services on SERVER

3. **Individual User Permissions**
   - **Risk:** Direct user permissions instead of group-based
   - **Impact:** Difficult to manage, audit, and revoke
   - **Action:** Move users to appropriate security groups
   - **Users:** atelier, chagnong, birisd, viaur, tallm

### 🟡 HIGH PRIORITY (Within 30 Days)

4. **Pre-Windows 2000 Compatible Access Group**
   - **Risk:** 1,176 entries with legacy security model
   - **Impact:** Potential security vulnerability
   - **Action:** Test removal in non-production, then remove
   - **Validation:** Monitor event logs for authentication failures

5. **SBS Folder Operators Cleanup**
   - **Risk:** 168 entries for end-of-life product
   - **Impact:** Unnecessary permissions
   - **Action:** Remove if Small Business Server migrated
   - **Validation:** Check for SBS services/features

6. **Consolidate Duplicate Domain Admins Permissions**
   - **Risk:** Performance degradation
   - **Impact:** 420-588 duplicate entries
   - **Action:** Run AD database cleanup script
   - **Benefit:** Faster AD queries, cleaner audit logs

### 🟢 MEDIUM PRIORITY (Within 90 Days)

7. **Enable Auditing on Sensitive Folders**
   - Accounting (D:\SharedData\Accounting)
   - HR (D:\SharedData\HR)
   - IT (D:\SharedData\IT)
   - **Action:** Enable success/failure auditing for all access

8. **Review Account Operators Group Membership**
   - **Risk:** GenericAll rights on computers
   - **Impact:** 82 computers affected
   - **Action:** Verify membership, limit to necessary personnel

9. **Implement Least Privilege for Machinist Group**
   - **Current:** Read, Write, Modify on Production folder
   - **Risk:** Potential data modification/deletion
   - **Action:** Evaluate if Delete permission needed

10. **Standardize Computer Naming Convention**
    - **Current:** Mixed naming (DP-*, old names like ROBERT-PC)
    - **Impact:** Difficult to identify/manage
    - **Action:** Implement consistent naming policy

---

## 8. Exposed Data Categories

### By Sensitivity Level

#### 🔴 CRITICAL SENSITIVITY
| Data Type | Location | Access Groups | Risk |
|-----------|----------|---------------|------|
| Financial Records | D:\SharedData\Accounting | AdminIT, Accounting | High - Regulatory compliance |
| Employee Data | D:\SharedData\HR | AdminIT, HR | High - Privacy laws |
| System Credentials | D:\SharedData\IT | AdminIT, IT | Critical - Full compromise |
| Customer Information | D:\SharedData\Sales | AdminIT, Sellers, Management | High - GDPR/Privacy |

#### 🟡 MEDIUM SENSITIVITY
| Data Type | Location | Access Groups | Risk |
|-----------|----------|---------------|------|
| Product Designs | D:\SharedData\Engineering | AdminIT, Engineering, Management | Medium - IP theft |
| Manufacturing Processes | D:\SharedData\Production | AdminIT, ProductionMgmt, Machinist | Medium - Trade secrets |
| Vendor Contracts | D:\SharedData\Purchasing | AdminIT, Buyer, Management | Medium - Business impact |
| Business Reports | D:\SharedData\Management | AdminIT, Management | Medium - Strategic data |

#### 🟢 LOW SENSITIVITY
| Data Type | Location | Access Groups | Risk |
|-----------|----------|---------------|------|
| General Shared Files | D:\SharedData\Public | All Employees | Low - Public information |

---

## 9. Network Exposure Points

### VPN Access Users
Users with VPN_Access group membership can access resources remotely:
- 47 users have VPN access
- Can reach all internal shares when connected
- **Recommendation:** Implement MFA for VPN access

### Remote Desktop Users
- luminet user has Remote Desktop access
- Power User Template has Remote Desktop permissions
- **Recommendation:** Monitor RDP sessions, restrict to IT staff

### Mobile Users
Users in Mobile Users group (subset of admins):
- Can access resources via mobile devices
- **Recommendation:** Ensure mobile device management (MDM) in place

---

## 10. Cleanup Scripts and Procedures

### 10.1 Remove "Everyone" ExtendedRight Permissions

```powershell
# Script to remove Everyone group ExtendedRight from all computers
Import-Module ActiveDirectory

$computers = Get-ADComputer -Filter * -SearchBase "DC=controlgmc,DC=local"

foreach ($computer in $computers) {
    $computerDN = $computer.DistinguishedName
    
    # Get current ACL
    $acl = Get-Acl "AD:$computerDN"
    
    # Find and remove Everyone ExtendedRight entries
    $acl.Access | Where-Object {
        $_.IdentityReference -eq "Everyone" -and 
        $_.ActiveDirectoryRights -match "ExtendedRight"
    } | ForEach-Object {
        $acl.RemoveAccessRule($_) | Out-Null
        Write-Host "Removed Everyone ExtendedRight from $($computer.Name)"
    }
    
    # Apply updated ACL
    Set-Acl "AD:$computerDN" -AclObject $acl
}

Write-Host "Cleanup completed. Review changes before finalizing."
```

### 10.2 Remove Pre-Windows 2000 Compatible Access

```powershell
# Script to remove Pre-Windows 2000 Compatible Access permissions
Import-Module ActiveDirectory

$computers = Get-ADComputer -Filter * -SearchBase "DC=controlgmc,DC=local"
$legacyGroup = "BUILTIN\Pre-Windows 2000 Compatible Access"

foreach ($computer in $computers) {
    $computerDN = $computer.DistinguishedName
    $acl = Get-Acl "AD:$computerDN"
    
    # Remove legacy group entries
    $removed = $false
    $acl.Access | Where-Object {
        $_.IdentityReference -eq $legacyGroup
    } | ForEach-Object {
        $acl.RemoveAccessRule($_) | Out-Null
        $removed = $true
    }
    
    if ($removed) {
        Set-Acl "AD:$computerDN" -AclObject $acl
        Write-Host "Removed legacy permissions from $($computer.Name)"
    }
}
```

### 10.3 Consolidate Duplicate Domain Admins Permissions

```powershell
# Script to remove duplicate Domain Admins WriteProperty entries
Import-Module ActiveDirectory

$computers = Get-ADComputer -Filter * -SearchBase "DC=controlgmc,DC=local"

foreach ($computer in $computers) {
    $computerDN = $computer.DistinguishedName
    $acl = Get-Acl "AD:$computerDN"
    
    # Group by identity and rights to find duplicates
    $groupedACEs = $acl.Access | Where-Object {
        $_.IdentityReference -match "Domain Admins"
    } | Group-Object IdentityReference, ActiveDirectoryRights, InheritanceType
    
    # Keep only first entry of each group, remove rest
    foreach ($group in $groupedACEs) {
        if ($group.Count -gt 1) {
            $group.Group | Select-Object -Skip 1 | ForEach-Object {
                $acl.RemoveAccessRule($_) | Out-Null
            }
            Write-Host "Removed $($group.Count - 1) duplicate(s) from $($computer.Name)"
        }
    }
    
    Set-Acl "AD:$computerDN" -AclObject $acl
}
```

### 10.4 Replace Individual User Permissions with Groups

```powershell
# Script to identify and report individual user permissions
Import-Module ActiveDirectory

$computers = Get-ADComputer -Filter * -SearchBase "DC=controlgmc,DC=local"
$userPermissions = @()

foreach ($computer in $computers) {
    $computerDN = $computer.DistinguishedName
    $acl = Get-Acl "AD:$computerDN"
    
    # Find non-built-in user accounts
    $acl.Access | Where-Object {
        $_.IdentityReference -match "CONTROLGMC\\" -and
        $_.IdentityReference -notmatch "Domain Admins|Enterprise Admins" -and
        $_.IdentityReference -notmatch "\\[A-Z]+" # Exclude groups
    } | ForEach-Object {
        $userPermissions += [PSCustomObject]@{
            Computer = $computer.Name
            User = $_.IdentityReference
            Rights = $_.ActiveDirectoryRights
            Type = $_.AccessControlType
        }
    }
}

$userPermissions | Export-Csv "IndividualUserPermissions.csv" -NoTypeInformation
Write-Host "Found $($userPermissions.Count) individual user permissions"
$userPermissions | Format-Table -AutoSize
```

---

## 11. Monitoring and Auditing Recommendations

### Enable Success/Failure Auditing
```powershell
# Enable auditing on sensitive folders
$folders = @(
    "D:\SharedData\Accounting",
    "D:\SharedData\HR",
    "D:\SharedData\IT",
    "D:\SharedData\Sales"
)

foreach ($folder in $folders) {
    $acl = Get-Acl $folder
    
    # Add auditing rule for all users
    $auditRule = New-Object System.Security.AccessControl.FileSystemAuditRule(
        "Everyone",
        "FullControl",
        "ContainerInherit,ObjectInherit",
        "None",
        "Success,Failure"
    )
    
    $acl.AddAuditRule($auditRule)
    Set-Acl $folder -AclObject $acl
    
    Write-Host "Enabled auditing on $folder"
}
```

### Monitor AD Changes
```powershell
# Create scheduled task to monitor AD permission changes
$script = @"
Get-EventLog -LogName Security -InstanceId 4662 -After (Get-Date).AddHours(-24) |
Where-Object { \$_.Message -match "Computer" } |
Export-Csv "ADPermissionChanges_\$(Get-Date -Format 'yyyyMMdd').csv"
"@

$script | Out-File "MonitorADChanges.ps1"
```

---

## 12. Compliance Considerations

### Data Protection Regulations
- **GDPR:** Employee data (HR), customer data (Sales)
- **SOX:** Financial records (Accounting)
- **PCI DSS:** If credit card data stored (review Sales/Accounting)

### Access Control Requirements
- Implement role-based access control (RBAC)
- Regular access reviews (quarterly)
- Principle of least privilege
- Separation of duties for financial systems

### Audit Trail Requirements
- Log all access to sensitive folders
- Retain logs per regulatory requirements
- Implement SIEM for centralized logging
- Alert on suspicious access patterns

---

## 13. Next Steps Action Plan

### Week 1
- [ ] Review and validate Exchange Server status
- [ ] Export list of individual user permissions
- [ ] Document current file server shares and permissions
- [ ] Enable auditing on critical folders

### Week 2-3
- [ ] Remove "Everyone" ExtendedRight permissions
- [ ] Test Pre-Windows 2000 Compatible Access removal in lab
- [ ] Create security groups for users with direct permissions
- [ ] Implement MFA for VPN access

### Week 4
- [ ] Remove Pre-Windows 2000 Compatible Access (if test successful)
- [ ] Remove or update Exchange Enterprise Servers permissions
- [ ] Consolidate duplicate Domain Admins entries
- [ ] Deploy auditing and monitoring scripts

### Month 2
- [ ] Conduct full access review with department managers
- [ ] Implement least privilege adjustments
- [ ] Remove SBS Folder Operators permissions
- [ ] Standardize computer naming convention

### Month 3
- [ ] Full security audit of implemented changes
- [ ] Update documentation
- [ ] Train IT staff on new procedures
- [ ] Establish ongoing review schedule

---

## 14. Additional Resources

### Generated Files
- `DuplicatePermissionsSummary.csv` - 756 duplicate permission types
- `AllDuplicatePermissions.csv` - 2,688 individual duplicate entries
- `03_ComputerPermissions.csv` - Full permission audit (4,458 entries)
- `ADConfiguration.json` - Configuration with permission templates

### Microsoft Documentation
- [Active Directory Security Best Practices](https://docs.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices)
- [Securing Privileged Access](https://docs.microsoft.com/en-us/security/privileged-access-workstations/)
- [Windows Server Security](https://docs.microsoft.com/en-us/windows-server/security/)

---

**Document Owner:** IT Security Team  
**Review Schedule:** Quarterly  
**Last Updated:** December 22, 2025  
**Classification:** Internal Use Only
