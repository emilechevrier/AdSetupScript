# Access Control Reports - Detailed Guide

**Last Updated**: December 22, 2025  
**Version**: 1.0

---

## What Was Created

This guide details the access control reporting system created from your ADConfiguration.json.

### Files Generated

#### 1. AccessControl_Report.html
Interactive web dashboard with 4 tabs:
- **By Folder**: Shows all users per folder (9 folders)
- **By User**: Shows all folders per user (47 users) with color coding
- **Cleanup Recommendations**: Priority action items
- **Detailed Report**: All 294 access entries with search

#### 2. AccessControl_DetailedReport.csv (294 rows)
Complete access matrix showing:
- FolderPath, FolderName, FolderDescription
- GroupName, GroupDisplayName, GroupExistsInAD, ADGroupName
- Rights (Read, Write, Modify, Delete, FullControl)
- ApplyToChildren (inheritance)
- Username, FirstName, LastName, Email
- AllUserGroups, UserEnabled

#### 3. AccessControl_UserSummary.csv (47 rows)
Per-user summary:
- Username, FirstName, LastName, Email
- TotalFoldersAccess (1-9 count)
- FoldersAccessed (comma-separated list)
- MemberOfGroups (all group memberships)
- HighestRights (most permissive access level)
- UserEnabled (account status)

#### 4. AccessControl_FolderSummary.csv (9 rows)
Per-folder summary:
- FolderPath (D:\SharedData\[folder])
- FolderName, FolderDescription
- TotalUsers (count of users with access)
- Groups (security groups granting access)
- Users (comma-separated username list)

#### 5. AccessControl_CleanupRecommendations.csv
Priority items:
- Priority (HIGH, MEDIUM, LOW)
- Category (Sensitive Folders, Over-Permissioned Users, Missing Groups)
- Issue (specific concern)
- Recommendation (suggested action)
- AffectedItems (users/folders/groups)

---

## Data Source Confirmation

### ✅ Based on ADConfiguration.json

**Every entry in these reports comes directly from your configuration file:**

```json
ADConfiguration.json
├── users[] (47 enabled accounts)
│   ├── username, firstName, lastName, email
│   ├── groups[] (group memberships)
│   └── enabled (true/false)
├── groups[] (11 security groups)
│   ├── name, displayName, description
│   ├── existsInAD (true/false)
│   ├── adGroupName (AD object name)
│   └── permissions.type
└── fileServerConfiguration
    ├── basePath ("D:\\SharedData")
    └── folders[] (9 folders)
        ├── path (folder name)
        ├── description
        └── permissions[]
            ├── group (which group)
            ├── rights[] (Read, Write, Modify, Delete, FullControl)
            └── applyToChildren (true/false)
```

### How Data Flows

1. **Script reads ADConfiguration.json**
   ```powershell
   $config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
   ```

2. **Iterates through folders**
   ```powershell
   foreach ($folder in $config.fileServerConfiguration.folders) {
       foreach ($permission in $folder.permissions) {
           # Find group definition
           $group = $config.groups | Where-Object { $_.name -eq $permission.group }
           
           # Find all users in this group
           $members = $config.users | Where-Object { 
               $_.enabled -and $_.groups -contains $group.name 
           }
           
           # Create entry for each user
           foreach ($user in $members) {
               # Generate access entry
           }
       }
   }
   ```

3. **Generates 294 access entries**
   - User X → Member of Group Y → Group Y has access to Folder Z → Entry created

4. **Exports to CSV and HTML**
   - All 294 entries written to CSV
   - Grouped by folder and by user
   - Rendered in interactive HTML

### What This Means

✅ **Reports show CONFIGURED state** (what's in ADConfiguration.json)  
✅ **NOT current AD state** (what's actually in Active Directory)  
✅ **This is the "desired" state** after deployment  
✅ **To sync with AD**: Run Configure-ServerAD.ps1  

---

## Current Statistics

### User Distribution by Group

| Group | Users | Folder Access | Access Level |
|-------|-------|---------------|--------------|
| AdminIT | 21 | 9 folders | FullControl (all folders) |
| Sellers | 5 | 8 folders | Sales (RWD), others via AdminIT |
| Management | 3 | 8 folders | Management (RWD), read to Sales/Engineering/Purchasing |
| IT | 3 | 8 folders | IT (RWD), others via support role |
| Employee | 14 | 1 folder | Public (Read-only) |
| Machinist | 2 | 8 folders | Production (RW), others via shared access |
| ProductionManagement | 1 | 8 folders | Production (RWD), others via management |

**Missing Groups** (0 users currently):
- Accounting (existsInAD: false)
- HR (existsInAD: false)
- Engineering (existsInAD: false)
- Buyer (existsInAD: false)

### Folder Access Summary

| Folder | Total Users | Primary Group | Secondary Access |
|--------|-------------|---------------|------------------|
| Accounting | 21 | AdminIT (21) | Accounting (0 - group doesn't exist yet) |
| Sales | 26 | AdminIT (21), Sellers (5) | Management (3 - read-only) |
| HR | 21 | AdminIT (21) | HR (0 - group doesn't exist yet) |
| Management | 24 | AdminIT (21), Management (3) | None |
| Engineering | 24 | AdminIT (21), Engineering (0) | Management (3 - read-only) |
| IT | 24 | AdminIT (21), IT (3) | None |
| Production | 27 | AdminIT (21), ProductionManagement (1), Machinist (2) | None |
| Purchasing | 24 | AdminIT (21), Buyer (0) | Management (3 - read-only) |
| Public | 47 | All users | Employee (14), others via primary groups |

### Access Level Distribution

| Rights Level | User Count | Folders Affected | Groups |
|--------------|------------|------------------|--------|
| FullControl | 21 | All 9 folders | AdminIT |
| ReadWriteDelete | Various | Department folders | Sellers, Management, IT, Accounting*, HR*, Engineering*, Buyer* |
| ReadModify | 2 | Production | Machinist |
| Read | 14 | Public | Employee |

*Groups exist in config but not yet created in AD

---

## How to Use for Cleanup

### Step 1: Review Sensitive Folders

**Start with folders containing sensitive data:**

#### Accounting Folder
```
Current Access: 21 users (all AdminIT members)
Concern: Financial data accessible to non-accounting staff
Question: Which AdminIT members actually need accounting access?
Action: Consider creating Accounting group, move users out of AdminIT
```

**Query**: Open AccessControl_Report.html → By Folder tab → Find "Accounting"

**Review Questions**:
- Does foresta (Sales) need accounting access?
- Does chagnong (Sales) need accounting access?
- Does birisd (Employee role) need accounting access?

#### HR Folder
```
Current Access: 21 users (all AdminIT members)
Concern: Employee personal data accessible to non-HR staff
Question: Only HR staff and IT admins should have access
Action: Create HR group, limit AdminIT access to IT managers only
```

#### IT Folder
```
Current Access: 24 users (AdminIT + IT support)
Concern: System configurations and passwords
Question: Does entire AdminIT group need this access?
Action: Separate "IT Admin" from "Department Admin" roles
```

### Step 2: Identify Over-Permissioned Users

**Look for RED users (7+ folder access):**

#### Current RED Users (21 users - all AdminIT)

**Expected RED Users** (appropriate):
- Administrator, viaur, ouspenskif - True IT admins
- serviceaccount, adminited, adminautomate - Service accounts

**Question RED Users** (may need review):
- **foresta** (AdminIT + Sellers) - Sales role, why full admin?
- **chagnong** (AdminIT + Sellers) - Sales role, why full admin?
- **beaudryc** (AdminIT + Sellers) - Sales role, why full admin?
- **chagnond** (AdminIT + Sellers) - Sales role, why full admin?
- **birisd** (AdminIT + Employee) - Basic employee role, why admin?
- **dubec** (AdminIT + Employee) - Basic employee role, why admin?

**Recommendation**: Consider creating "Department Manager" group with specific folder access instead of full AdminIT

### Step 3: Check for Dual Group Memberships

**Users in multiple groups:**

| User | Groups | Folders | Issue |
|------|--------|---------|-------|
| foresta | AdminIT, Sellers | 9 | Admin + Sales role - separation of duties? |
| chagnong | AdminIT, Sellers | 9 | Admin + Sales role - separation of duties? |
| beaudryc | AdminIT, Sellers | 9 | Admin + Sales role - separation of duties? |
| chagnond | AdminIT, Sellers | 9 | Admin + Sales role - separation of duties? |
| birisd | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| dubec | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| berkovitsd | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| zarkovas | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| dobindad | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| avilap | AdminIT, Management | 9 | Admin + Management - both have high access |
| solanoe | AdminIT, Management | 9 | Admin + Management - both have high access |
| quintinoo | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| Mondorm | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |
| chevriere | AdminIT, Employee | 9 | Admin + basic user - redundant Employee membership |

**Pattern 1**: AdminIT + Sellers (4 users)
- Issue: Mixing administrative and sales operational roles
- Recommendation: Create "Sales Manager" role with Sales + Management folder access
- Remove from AdminIT unless they're actual IT staff

**Pattern 2**: AdminIT + Employee (8 users)
- Issue: Employee group is redundant when user has AdminIT (broader access)
- Recommendation: Remove from Employee group (cleanup only, no permission change)

**Pattern 3**: AdminIT + Management (2 users)
- Issue: Both groups have high permissions
- Recommendation: Keep if these are executive-level users, otherwise separate roles

### Step 4: Create Missing Groups

**4 groups defined in config but don't exist in AD yet:**

```powershell
# Create Accounting group
New-ADGroup -Name "Accounting" -GroupScope Global -GroupCategory Security `
    -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local" `
    -Description "Access to financial records and accounting systems"

# Create HR group
New-ADGroup -Name "HR" -GroupScope Global -GroupCategory Security `
    -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local" `
    -Description "Access to employee data and HR systems"

# Create Engineering group
New-ADGroup -Name "Engineering" -GroupScope Global -GroupCategory Security `
    -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local" `
    -Description "Access to engineering projects and technical documentation"

# Create Buyer group
New-ADGroup -Name "Buyer" -GroupScope Global -GroupCategory Security `
    -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local" `
    -Description "Access to procurement and vendor information"
```

**After creating groups**:
1. Update ADConfiguration.json - set `existsInAD: true`
2. Set `adGroupName` to match actual AD group name
3. Add users to these groups (remove from AdminIT if appropriate)
4. Regenerate reports to verify

### Step 5: Export for Manager Approval

**Per-Department Exports:**

```powershell
# Export Accounting folder access
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.FolderName -eq "Accounting" } |
    Select-Object Username, FirstName, LastName, Email, Rights |
    Export-Csv "Accounting_AccessReview.csv" -NoTypeInformation

# Export Sales folder access
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.FolderName -eq "Sales" } |
    Select-Object Username, FirstName, LastName, Email, Rights |
    Export-Csv "Sales_AccessReview.csv" -NoTypeInformation

# Export HR folder access
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.FolderName -eq "HR" } |
    Select-Object Username, FirstName, LastName, Email, Rights |
    Export-Csv "HR_AccessReview.csv" -NoTypeInformation

# Continue for other folders...
```

**Email to Department Managers:**
```
Subject: [Department] Folder Access Review - Action Required

Hi [Manager Name],

Attached is the current list of users who can access the [Department] shared folder.

Please review and respond by [deadline]:
1. Which users should RETAIN access?
2. Which users should be REMOVED?
3. Should any users have their access level changed (e.g., Read instead of Modify)?

Current folder location: D:\SharedData\[Department]
Total users with access: [count]

Please reply with your approval or requested changes.

Best regards,
IT Department
```

### Step 6: Plan Changes

**Example Cleanup Plan:**

| User | Current Groups | Current Access | Proposed Change | Reason |
|------|---------------|----------------|-----------------|---------|
| foresta | AdminIT, Sellers | 9 folders (Full) | Keep AdminIT only | If IT staff |
| foresta | AdminIT, Sellers | 9 folders (Full) | Move to Sellers + Management | If sales manager |
| chagnong | AdminIT, Sellers | 9 folders (Full) | Keep AdminIT only | If IT staff |
| birisd | AdminIT, Employee | 9 folders (Full) | Keep AdminIT, remove Employee | Employee is redundant |
| dubec | AdminIT, Employee | 9 folders (Full) | Keep AdminIT, remove Employee | Employee is redundant |
| mirons | Employee | 1 folder (Read) | No change | Appropriate for basic employee |

### Step 7: Implement Changes

**Update ADConfiguration.json:**

```json
// Before
{
  "username": "foresta",
  "groups": ["AdminIT", "Sellers"],
  "enabled": true
}

// After (if keeping IT admin role only)
{
  "username": "foresta",
  "groups": ["AdminIT"],
  "enabled": true
}

// Or after (if sales manager, not IT)
{
  "username": "foresta",
  "groups": ["Sellers", "Management"],
  "enabled": true
}
```

**Regenerate reports:**
```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
.\Generate-AccessControlReport.ps1
```

**Verify changes:**
1. Open new AccessControl_Report.html
2. Check By User tab - user's folder count should decrease
3. Check By Folder tab - sensitive folders should have fewer users
4. Export new CSVs for before/after comparison

**Deploy to AD:**
```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript"
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"
```

---

## Example Queries

### Query 1: Who can access Accounting folder?

**Web Report**:
1. Open AccessControl_Report.html
2. Tab: By Folder
3. Find: Accounting
4. Result: 21 users listed

**PowerShell**:
```powershell
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.FolderName -eq "Accounting" } |
    Select-Object Username, FirstName, LastName, Rights |
    Format-Table
```

### Query 2: What can user 'foresta' access?

**Web Report**:
1. Open AccessControl_Report.html
2. Tab: By User
3. Search: foresta
4. Result: 9 folders (Accounting, Sales, HR, Management, Engineering, IT, Production, Purchasing, Public)

**PowerShell**:
```powershell
Import-Csv .\AccessControl_UserSummary.csv | 
    Where-Object { $_.Username -eq "foresta" } |
    Select-Object Username, TotalFoldersAccess, FoldersAccessed, MemberOfGroups, HighestRights |
    Format-List
```

### Query 3: Who has FullControl rights?

**PowerShell**:
```powershell
Import-Csv .\AccessControl_UserSummary.csv | 
    Where-Object { $_.HighestRights -eq "FullControl" } |
    Select-Object Username, FirstName, LastName, TotalFoldersAccess, MemberOfGroups |
    Format-Table
```

### Query 4: Users with access to 7+ folders (over-permissioned)

**Web Report**:
1. Open AccessControl_Report.html
2. Tab: By User
3. Look for: RED rows
4. Sort by: TotalFoldersAccess (descending)

**PowerShell**:
```powershell
Import-Csv .\AccessControl_UserSummary.csv | 
    Where-Object { [int]$_.TotalFoldersAccess -ge 7 } |
    Sort-Object { [int]$_.TotalFoldersAccess } -Descending |
    Select-Object Username, TotalFoldersAccess, FoldersAccessed, MemberOfGroups |
    Format-Table
```

### Query 5: All members of AdminIT group

**PowerShell**:
```powershell
$config = Get-Content "..\ADConfiguration.json" -Raw | ConvertFrom-Json
$config.users | 
    Where-Object { $_.enabled -and $_.groups -contains "AdminIT" } |
    Select-Object username, firstName, lastName, email, @{N='AllGroups';E={$_.groups -join ', '}} |
    Format-Table
```

### Query 6: Folders with no assigned users (missing groups)

**PowerShell**:
```powershell
Import-Csv .\AccessControl_FolderSummary.csv | 
    Where-Object { [int]$_.TotalUsers -eq 21 } |  # Only AdminIT has access
    Select-Object FolderName, FolderDescription, Groups, TotalUsers |
    Format-Table
```

Result should show folders where department groups don't exist yet:
- Accounting (only AdminIT, Accounting group missing)
- HR (only AdminIT, HR group missing)
- Engineering (only AdminIT, Engineering group missing)
- Purchasing (only AdminIT, Buyer group missing)

---

## Regenerating After Changes

### When to Regenerate

- ✅ After editing ADConfiguration.json
- ✅ After adding/removing users
- ✅ After changing group memberships
- ✅ After adding/removing folders
- ✅ Before deploying to AD (verify configuration)
- ✅ After deploying to AD (document final state)
- ✅ Monthly for regular audits

### How to Regenerate

```powershell
# Navigate to Graphic folder
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"

# Run report generation script
.\Generate-AccessControlReport.ps1

# Result: 5 files updated
# - AccessControl_Report.html
# - AccessControl_DetailedReport.csv
# - AccessControl_UserSummary.csv
# - AccessControl_FolderSummary.csv
# - AccessControl_CleanupRecommendations.csv
```

### Time Required
- Script execution: ~5-10 seconds
- File generation: 5 files
- No AD queries required (all from config file)

### What Gets Updated

**HTML Dashboard**:
- Tab 1 (By Folder): Updated folder summaries
- Tab 2 (By User): Updated user access counts and color coding
- Tab 3 (Cleanup Recommendations): Refreshed priority items
- Tab 4 (Detailed Report): All 294+ entries regenerated
- "Generated on" timestamp updated

**CSV Files**:
- All entries regenerated from current config
- Timestamps updated
- Row counts may change if users/folders added/removed

---

## File Locations

### Generated Files
```
C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic\
├── AccessControl_Report.html              # Main dashboard
├── AccessControl_DetailedReport.csv       # 294 rows
├── AccessControl_UserSummary.csv          # 47 rows
├── AccessControl_FolderSummary.csv        # 9 rows
└── AccessControl_CleanupRecommendations.csv
```

### Source File
```
C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\
└── ADConfiguration.json                   # Single source of truth
```

### Scripts
```
C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic\
└── Generate-AccessControlReport.ps1       # Report generation script
```

### Documentation
```
C:\Users\chevriere\Documents\ADSetupScript\Documentation\
├── USER_GUIDE.md                          # Complete user guide
├── ACCESS_CONTROL_GUIDE.md                # This file
└── GRAPHICS_GUIDE.md                      # Visual diagrams guide
```

---

## Summary

### Key Points

✅ **All data from ADConfiguration.json** - Single source of truth  
✅ **294 access entries** - Complete user-folder-permission matrix  
✅ **47 enabled users** - All active accounts analyzed  
✅ **9 shared folders** - Complete folder structure  
✅ **11 security groups** - 7 exist in AD, 4 need creation  
✅ **Color-coded dashboard** - Easy identification of over-permissioned users  
✅ **CSV exports** - Ready for manager approval  
✅ **Cleanup recommendations** - Prioritized action items  
✅ **Quick regeneration** - 5-10 seconds to refresh all reports  

### Next Steps

1. ✅ Review AccessControl_Report.html (all 4 tabs)
2. ⏳ Create 4 missing AD groups (Accounting, HR, Engineering, Buyer)
3. ⏳ Export folder access CSVs to department managers
4. ⏳ Collect approval for access changes
5. ⏳ Update ADConfiguration.json with approved changes
6. ⏳ Regenerate reports to verify
7. ⏳ Deploy to AD with Configure-ServerAD.ps1
8. ⏳ Final verification and documentation

---

**For additional help, see**:
- [USER_GUIDE.md](USER_GUIDE.md) - Complete system documentation
- [GRAPHICS_GUIDE.md](GRAPHICS_GUIDE.md) - Visual diagram guide
- [../README.md](../README.md) - Project overview

**Last Updated**: December 22, 2025
