# Active Directory Permission & Access Control - Complete User Guide

**Last Updated**: December 22, 2025  
**Version**: 1.0  
**Domain**: CONTROLGMC.local

---

## Table of Contents

1. [Overview](#overview)
2. [System Architecture](#system-architecture)
3. [Getting Started](#getting-started)
4. [Permission Graphics System](#permission-graphics-system)
5. [Access Control Reports](#access-control-reports)
6. [How to Refresh Data](#how-to-refresh-data)
7. [Cleanup Workflow](#cleanup-workflow)
8. [Interpreting the Reports](#interpreting-the-reports)
9. [Common Tasks](#common-tasks)
10. [Troubleshooting](#troubleshooting)
11. [File Reference](#file-reference)

---

## Overview

This system provides comprehensive visualization and reporting for Active Directory permissions and file server access control. Everything is generated from a single source of truth: **ADConfiguration.json**.

### What Does This System Do?

1. **Visual Diagrams**: Creates 6 interactive Mermaid diagrams showing user-group relationships, permission hierarchies, and security risks
2. **Access Control Reports**: Generates detailed reports showing exactly who can access which folders through which groups
3. **Cleanup Guidance**: Identifies over-permissioned users, missing AD groups, and sensitive folder access
4. **Export Capabilities**: All data available in CSV format for manager approval and audit trails

### Key Statistics (Current Configuration)

- **Users**: 47 enabled accounts
- **Security Groups**: 11 groups (7 exist in AD, 4 need creation)
- **Domain Computers**: 84 computer objects
- **Shared Folders**: 9 departmental folders on D:\SharedData
- **Access Entries**: 294 user-folder-permission combinations

---

## System Architecture

```
ADConfiguration.json (Single Source of Truth)
        │
        ├─────────────────────┬──────────────────────┐
        ↓                     ↓                      ↓
Generate-PermissionGraphics   Generate-AccessControl   Configure Scripts
        │                     │                      │
        ↓                     ↓                      ↓
  Visual Diagrams        Access Reports         AD Deployment
   (6 HTML files)      (4 CSV + 1 HTML)      (Azure AD + Server)
```

### Directory Structure

```
ADSetupScript/
├── Documentation/                    # 📚 All documentation files
│   ├── USER_GUIDE.md               # This comprehensive guide
│   ├── ACCESS_CONTROL_GUIDE.md     # Detailed access control documentation
│   └── GRAPHICS_GUIDE.md           # Visual diagrams documentation
├── ConfigurationFile/
│   ├── ADConfiguration.json        # 🔑 Single source of truth
│   └── Graphic/                    # Generated outputs
│       ├── Generate-PermissionGraphics.ps1      # Script to create diagrams
│       ├── Generate-AccessControlReport.ps1     # Script to create reports
│       ├── 01-06_*.html           # Interactive diagrams
│       ├── AccessControl_Report.html           # Main dashboard
│       ├── AccessControl_*.csv                 # Exportable data
│       └── index.html                          # Diagram navigation
├── Configure-AzureAD.ps1           # Azure AD deployment
├── Configure-ServerAD.ps1          # On-premises deployment
├── Configure-GroupPolicies.ps1     # GPO management
└── README.md                        # Project overview
```

---

## Getting Started

### Step 1: Open the Main Dashboard

Open the access control report in your browser:
```
file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/AccessControl_Report.html
```

**This report is 100% based on your current ADConfiguration.json** - every user, group, and folder permission shown comes directly from that configuration file.

### Step 2: Explore the Visual Diagrams

Navigate to the graphics index page:
```
file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/index.html
```

This provides links to all 6 interactive diagrams.

### Step 3: Review CSV Exports

Open the CSV files in Excel for detailed analysis:
- `AccessControl_DetailedReport.csv` - All 294 access entries
- `AccessControl_UserSummary.csv` - Per-user access summary
- `AccessControl_FolderSummary.csv` - Per-folder user lists
- `AccessControl_CleanupRecommendations.csv` - Priority action items

---

## Permission Graphics System

### Available Diagrams

#### 1. User-Group Assignments (01_UserGroupAssignments.html)
**Purpose**: Shows which users belong to which security groups

**What You See**:
- 47 users organized by their primary group
- Group membership relationships
- AdminIT members (21 users)
- Department-specific groups (Sellers, Management, IT, etc.)
- Employee group (basic access users)

**How to Use**:
- Identify users with AdminIT access
- See group distribution
- Find users who should be moved to different groups

**Example**:
```
AdminIT Group → foresta (also in Sellers)
              → chagnong (also in Sellers)
              → birisd (also in Employee)
```

#### 2. Group Hierarchy (02_GroupHierarchy.html)
**Purpose**: Displays permission levels from Admin to Basic

**What You See**:
```
Administrator Level
  ├── AdminIT (FullControl)
Power User Level
  ├── IT (ReadWriteDelete + Extended)
  ├── Management (ReadWriteDelete)
Standard User Level
  ├── Accounting, Sellers, HR, Engineering, etc. (ReadWriteDelete)
  ├── ProductionManagement, Machinist (ReadModify)
Basic Level
  └── Employee (Read-only)
```

**How to Use**:
- Understand permission structure
- Verify users are in appropriate level groups
- Plan group policy assignments

#### 3. File Server Permissions (03_FileServerPermissions.html)
**Purpose**: Shows folder access rights for each department

**What You See**:
- 9 folders on D:\SharedData
- Group access per folder (AdminIT, department groups)
- Permission types (FullControl, ReadWriteDelete, Read)
- Inheritance settings

**Folder Breakdown**:
```
Accounting     → AdminIT (Full), Accounting (RWD)
Sales          → AdminIT (Full), Sellers (RWD), Management (Read)
HR             → AdminIT (Full), HR (RWD)
Management     → AdminIT (Full), Management (RWD)
Engineering    → AdminIT (Full), Engineering (RWD), Management (Read)
IT             → AdminIT (Full), IT (RWD)
Production     → AdminIT (Full), ProductionManagement (RWD), Machinist (RW)
Purchasing     → AdminIT (Full), Buyer (RWD), Management (Read)
Public         → AdminIT (Full), Employee (Read)
```

**How to Use**:
- Verify folder permissions match business requirements
- Identify sensitive folders (Accounting, HR, IT)
- Check read-only vs full access assignments

#### 4. Computer Permissions (04_ComputerPermissions.html)
**Purpose**: Shows AD computer object permissions

**What You See**:
- 84 domain computers with permission assignments
- Group-based access control
- Permission types (GenericAll, WriteProperty, CreateChild, etc.)

**How to Use**:
- Review who can manage computer objects in AD
- Identify excessive permissions on computers
- Plan computer permission cleanup (see directoryAccess.md)

#### 5. Security Risks (05_SecurityRisks.html)
**Purpose**: Highlights potential security concerns

**Risk Categories**:

**CRITICAL** (Immediate Action Required):
- Everyone group has ExtendedRight on all computers
- **Action**: Remove Everyone group permissions immediately

**HIGH** (Address Within 1 Week):
- Exchange Enterprise Servers permissions (504 entries) - verify Exchange is still in use
- Pre-Windows 2000 Compatible Access (1,092 entries) - legacy compatibility may not be needed
- 4 AD groups don't exist yet: Accounting, HR, Engineering, Buyer
- **Action**: Create missing groups, review legacy permissions

**MEDIUM** (Address Within 1 Month):
- Domain Admins has 546 duplicate permission entries
- SBS Folder Operators (168 entries) - Small Business Server may be legacy
- Multiple WriteProperty entries need consolidation
- **Action**: Consolidate duplicates, remove obsolete groups

**How to Use**:
1. Start with CRITICAL items - fix today
2. Schedule HIGH items for this week
3. Plan MEDIUM items for monthly maintenance
4. Export to CSV for tracking

#### 6. Overall Flow (06_OverallFlow.html)
**Purpose**: Shows the complete permission flow from AD to resources

**What You See**:
```
Active Directory
    ↓
Users (47 enabled)
    ↓
Security Groups (11 groups)
    ↓
    ├→ Computer Permissions (84 computers)
    ├→ File Server Access (9 folders)
    └→ Applications & Services
```

**How to Use**:
- Understand the big picture
- See how changes cascade through the system
- Training tool for new IT staff
- Presentation to management

### Diagram Features

All diagrams include:
- **Full-Screen Display**: Diagrams now use full browser width (recent fix applied)
- **Zoom Capability**: Use browser zoom (Ctrl + / Ctrl -)
- **Print to PDF**: File → Print → Save as PDF
- **Interactive Navigation**: Click through diagram elements
- **Color Coding**: Visual distinction between permission levels

---

## Access Control Reports

### Main Dashboard (AccessControl_Report.html)

**This report is generated directly from ADConfiguration.json** - every entry reflects your current configuration.

#### Tab 1: By Folder

**Purpose**: See all users who can access each folder

**Columns**:
- **FolderPath**: D:\SharedData\[folder]
- **TotalUsers**: Number of users with access
- **Groups**: Security groups that grant access
- **Users**: Complete list of usernames

**Example**:
```
Accounting
  TotalUsers: 21
  Groups: AdminIT, Accounting
  Users: Administrator, foresta, viaur, ouspenskif, chagnong, etc.
```

**How to Use**:
1. Find sensitive folders (Accounting, HR, IT)
2. Review complete user list
3. Identify users who shouldn't have access
4. Export to CSV
5. Send to department managers: "Do these users need access?"

**Sensitive Folders to Review First**:
- **Accounting**: Financial data - verify all 21 users need access
- **HR**: Employee data - highly sensitive
- **IT**: System files - should be limited to IT staff

#### Tab 2: By User

**Purpose**: See all folders each user can access

**Columns**:
- **Username**: User account
- **FirstName / LastName**: Full name
- **Email**: Contact information
- **TotalFoldersAccess**: Number of folders accessible
- **FoldersAccessed**: List of all folders
- **MemberOfGroups**: Security groups user belongs to
- **HighestRights**: Most permissive access level

**Color Coding**:
- 🔴 **RED**: 7+ folders (potential over-permissioning)
- 🟡 **YELLOW**: 4-6 folders (review recommended)
- 🟢 **GREEN**: 1-3 folders (typical department access)

**Example**:
```
foresta (RED)
  TotalFoldersAccess: 9
  FoldersAccessed: Accounting, Sales, HR, Management, Engineering, IT, Production, Purchasing, Public
  MemberOfGroups: AdminIT, Sellers
  HighestRights: FullControl
```

**How to Use**:
1. **Start with RED rows** - users with 7+ folder access
2. For each RED user, verify their job role requires that many folders
3. Check if user has multiple group memberships (e.g., foresta in both AdminIT and Sellers)
4. Review YELLOW rows - moderate access levels
5. Use search box to find specific users

**Questions to Ask**:
- Why is user X in both AdminIT and [Department] group?
- Does this user's job role require FullControl rights?
- Should this user be in a less privileged group?

#### Tab 3: Cleanup Recommendations

**Purpose**: Prioritized action items for access control cleanup

**Priority Levels**:
- **HIGH**: Security-sensitive folders or missing AD groups
- **MEDIUM**: Users with broad access or inactive accounts

**Current Recommendations**:

1. **HIGH**: Review Accounting folder access (21 users)
   - Contains financial data
   - Verify all users need access
   - Consider separating read vs write access

2. **HIGH**: Review HR folder access (21 users)
   - Highly sensitive employee data
   - Should be limited to HR staff only
   - Verify AdminIT access is necessary

3. **HIGH**: Review IT folder access (21 users)
   - System files and configurations
   - Should be limited to IT department
   - Consider removing non-IT AdminIT members

4. **MEDIUM**: User 'foresta' has access to 9 folders
   - Review if all access is necessary
   - Consider separating admin and sales roles
   - Multiple group memberships detected

5. **MEDIUM**: Multiple users in both AdminIT and department groups
   - foresta (AdminIT + Sellers)
   - chagnong (AdminIT + Sellers)
   - birisd (AdminIT + Employee)
   - Review if dual membership is necessary

6. **HIGH**: Missing AD Groups - 4 groups don't exist in Active Directory yet
   - Accounting (existsInAD: false)
   - HR (existsInAD: false)
   - Engineering (existsInAD: false)
   - Buyer (existsInAD: false)
   - **Action**: Create these groups before deploying permissions

**How to Use**:
1. Sort by Priority (HIGH first)
2. Start with missing AD groups - create them immediately
3. Review sensitive folder access (Accounting, HR, IT)
4. Identify users with broad access (9 folders)
5. Export to CSV for task tracking
6. Assign cleanup tasks to department managers

#### Tab 4: Detailed Report

**Purpose**: Complete list of all 294 access entries

**Columns**:
- FolderPath, FolderName, FolderDescription
- GroupName, GroupDisplayName, GroupExistsInAD, ADGroupName
- Rights (Read, Write, Modify, Delete, FullControl)
- ApplyToChildren (inheritance setting)
- Username, FirstName, LastName, Email
- AllUserGroups (complete group membership)
- UserEnabled (account status)

**How to Use**:
- Use search box to find specific users or folders
- Filter by HighestRights to find users with FullControl
- Export all 294 entries for comprehensive audit
- Cross-reference with AD audit data

**Search Examples**:
- Search "Accounting" - see all Accounting folder entries
- Search "FullControl" - find users with highest permissions
- Search "foresta" - see all folders this user can access

### CSV Export Files

All CSV files use UTF-8 encoding for Excel compatibility.

#### AccessControl_DetailedReport.csv
**294 rows** - One row per user-folder-permission combination

**Use Cases**:
- Complete audit trail
- Manager approval workflow
- Compliance reporting
- Historical comparison (save before/after cleanup)

#### AccessControl_UserSummary.csv
**47 rows** - One row per user

**Use Cases**:
- Identify over-permissioned users
- Review group memberships
- Plan user access changes
- Export to HR for user list verification

#### AccessControl_FolderSummary.csv
**9 rows** - One row per folder

**Use Cases**:
- Folder access overview
- Department manager review
- Security audit (sensitive folders)
- Plan folder permission changes

#### AccessControl_CleanupRecommendations.csv
**Priority action items**

**Use Cases**:
- Task list for IT team
- Management reporting
- Compliance checklist
- Track cleanup progress

---

## How to Refresh Data

### When to Refresh

Regenerate reports after:
1. **User changes**: Adding/removing users in ADConfiguration.json
2. **Group changes**: Modifying group memberships
3. **Folder changes**: Adding/removing folders or permissions
4. **AD deployment**: After running Configure-ServerAD.ps1
5. **Regular audits**: Monthly or quarterly review

### Refresh Steps

#### Option 1: Quick Refresh (Recommended)

Run the PowerShell script directly:

```powershell
# Navigate to Graphic folder
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"

# Regenerate access control reports
.\Generate-AccessControlReport.ps1

# Regenerate permission diagrams
.\Generate-PermissionGraphics.ps1
```

**What Gets Updated**:
- AccessControl_Report.html (all 4 tabs)
- All 4 CSV files
- All 6 diagram HTML files
- All diagram .mmd source files
- index.html navigation page

**Time Required**: ~10-15 seconds

#### Option 2: Refresh with Custom Config Path

If ADConfiguration.json is in a different location:

```powershell
# Specify custom config path
$configPath = "C:\Custom\Path\ADConfiguration.json"

# Regenerate reports
powershell -ExecutionPolicy Bypass -File .\Generate-AccessControlReport.ps1 -ConfigFilePath $configPath

# Regenerate diagrams
powershell -ExecutionPolicy Bypass -File .\Generate-PermissionGraphics.ps1 -ConfigFilePath $configPath
```

#### Option 3: Batch Refresh Script

Create a batch file for easy refresh:

```batch
@echo off
echo Refreshing Access Control Reports and Graphics...
cd /d "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
powershell -ExecutionPolicy Bypass -File .\Generate-AccessControlReport.ps1
powershell -ExecutionPolicy Bypass -File .\Generate-PermissionGraphics.ps1
echo.
echo Refresh complete! Press any key to exit.
pause
```

Save as `RefreshReports.bat` and double-click to run.

### Verify Refresh Was Successful

1. **Check file timestamps**: Ensure HTML and CSV files show current date/time
2. **Open AccessControl_Report.html**: Verify "Generated on" date is current
3. **Check statistics**: Ensure user/group counts match your configuration
4. **Review changes**: Compare new reports with previous versions

### What Gets Preserved

- ADConfiguration.json (source file never modified)
- Script files (.ps1 files never overwritten)
- Previous reports (manually rename to save history)

### Save History

To keep historical reports before refreshing:

```powershell
# Create archive folder
$date = Get-Date -Format "yyyy-MM-dd"
$archivePath = ".\Archive_$date"
New-Item -ItemType Directory -Path $archivePath

# Move current reports to archive
Move-Item "AccessControl_*.csv" $archivePath
Move-Item "AccessControl_Report.html" $archivePath

# Now regenerate fresh reports
.\Generate-AccessControlReport.ps1
```

---

## Cleanup Workflow

### Phase 1: Assessment (Week 1)

**Day 1-2: Review Reports**
1. Open AccessControl_Report.html → "By User" tab
2. Identify RED rows (users with 7+ folder access)
3. Review sensitive folders (Accounting, HR, IT) in "By Folder" tab
4. Export all 4 CSV files

**Day 3-4: Department Manager Review**
1. Send AccessControl_FolderSummary.csv to each department manager
2. Ask: "Do these users still need access to your department folder?"
3. Request removal list from each manager
4. Compile list of users to remove from each group

**Day 5: Create Missing AD Groups**
```powershell
# Create the 4 missing security groups
New-ADGroup -Name "Accounting" -GroupScope Global -GroupCategory Security -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local"
New-ADGroup -Name "HR" -GroupScope Global -GroupCategory Security -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local"
New-ADGroup -Name "Engineering" -GroupScope Global -GroupCategory Security -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local"
New-ADGroup -Name "Buyer" -GroupScope Global -GroupCategory Security -Path "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local"
```

### Phase 2: Planning (Week 2)

**Update ADConfiguration.json**

For each approved removal:
1. Find user in "users" array
2. Remove unnecessary group from "groups" array
3. Verify user still has appropriate base access

Example - Remove foresta from Sellers group:
```json
{
  "username": "foresta",
  "groups": ["AdminIT"],  // Removed "Sellers"
  "enabled": true
}
```

**Mark new groups as existing**:
```json
{
  "name": "Accounting",
  "existsInAD": true,  // Changed from false
  "adGroupName": "Accounting"
}
```

### Phase 3: Validation (Week 2-3)

**Regenerate Reports**
```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
.\Generate-AccessControlReport.ps1
```

**Verify Changes**:
1. Open new AccessControl_Report.html
2. Check user folder access counts decreased
3. Verify RED users moved to YELLOW or GREEN
4. Confirm sensitive folder user lists are appropriate
5. Export new CSVs for comparison

**Side-by-Side Comparison**:
```powershell
# Compare before/after user summaries
Compare-Object (Import-Csv .\Archive_2025-12-22\AccessControl_UserSummary.csv) `
               (Import-Csv .\AccessControl_UserSummary.csv) `
               -Property Username,TotalFoldersAccess
```

### Phase 4: Deployment (Week 3)

**Deploy to Active Directory**
```powershell
# Deploy on-premises AD changes
cd "C:\Users\chevriere\Documents\ADSetupScript"
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"

# Deploy Azure AD changes (if applicable)
.\Configure-AzureAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"
```

**Apply File Server Permissions**
```powershell
# Apply NTFS permissions (creates folders if needed)
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json" -CreateFolders
```

### Phase 5: Verification (Week 4)

**Test User Access**:
1. Have test user from each department verify folder access
2. Confirm removed users can no longer access restricted folders
3. Verify read-only users cannot create/modify files
4. Test AdminIT retains full access

**Final Report**:
```powershell
# Generate final post-cleanup report
.\Generate-AccessControlReport.ps1

# Compare statistics
# Before: 294 access entries, 21 users with 7+ folders
# After: [Check new counts]
```

**Document Results**:
- Users removed from groups: [count]
- Folders with reduced access: [list]
- Security improvements: [summary]
- Remaining items: [any issues]

### Phase 6: Ongoing Maintenance

**Monthly Tasks**:
1. Regenerate reports on 1st of month
2. Review new RED users (>7 folder access)
3. Check for inactive accounts
4. Verify department manager approval for sensitive folders

**Quarterly Tasks**:
1. Full access control review
2. Update ADConfiguration.json with org changes
3. Audit AdminIT membership
4. Review missing AD groups status

**Annual Tasks**:
1. Complete security audit
2. Verify all 294+ access entries are appropriate
3. Update documentation
4. Train new IT staff on system

---

## Interpreting the Reports

### Understanding Color Codes

#### Access Control Report - By User Tab

- **🔴 RED (7-9 folders)**: 
  - **Meaning**: User has broad access across multiple departments
  - **Typical**: AdminIT members (expected to have 9 folder access)
  - **Concern**: Non-admin users with 7+ folders may be over-permissioned
  - **Action**: Review job role - does user need access to all these folders?

- **🟡 YELLOW (4-6 folders)**:
  - **Meaning**: Moderate cross-departmental access
  - **Typical**: Management, IT support, cross-functional roles
  - **Concern**: Verify access matches job responsibilities
  - **Action**: Review if user can be moved to more specific group

- **🟢 GREEN (1-3 folders)**:
  - **Meaning**: Department-specific access
  - **Typical**: Standard users in department groups
  - **Ideal**: Most users should be GREEN
  - **Action**: Maintain current access level

### Understanding Permission Types

#### Rights Hierarchy (Least to Most Permissive)

1. **Read**:
   - View files and folders
   - Execute programs
   - List directory contents
   - **Cannot**: Create, modify, or delete
   - **Groups**: Employee, Management (read-only to some folders)

2. **Read + Write + Modify**:
   - All Read permissions
   - Create new files
   - Modify existing files
   - **Cannot**: Delete files or change permissions
   - **Groups**: Machinist (Production folder)

3. **Read + Write + Modify + Delete**:
   - All Modify permissions
   - Delete files and folders
   - **Cannot**: Change permissions or take ownership
   - **Groups**: Most department groups (Accounting, Sellers, HR, etc.)

4. **FullControl**:
   - All permissions above
   - Change permissions
   - Take ownership
   - Complete administrative control
   - **Groups**: AdminIT only

### Group Membership Patterns

#### Single Group Membership (Ideal)
```
User: mirons
Groups: Employee
Access: 1 folder (Public - Read only)
Status: ✅ Appropriate - standard employee
```

#### Multiple Group Membership (Review Required)
```
User: foresta
Groups: AdminIT, Sellers
Access: 9 folders (all folders)
Status: ⚠️ Review - does user need both admin and sales roles?
```

#### No Group Membership (Error)
```
User: [username]
Groups: (none)
Access: 0 folders
Status: ❌ Issue - user needs at least Employee group
```

### Folder Sensitivity Levels

#### CRITICAL (Highest Sensitivity)
- **HR**: Employee personal data, salaries, reviews
- **Accounting**: Financial records, bank accounts, taxes
- **IT**: System configurations, passwords, security settings
- **Review**: Quarterly minimum
- **Access**: Limit to department staff only

#### HIGH (Moderate Sensitivity)
- **Management**: Business strategy, confidential reports
- **Engineering**: Proprietary designs, intellectual property
- **Purchasing**: Vendor contracts, pricing negotiations
- **Review**: Semi-annually
- **Access**: Department + Management read-only

#### STANDARD (Normal Sensitivity)
- **Sales**: Customer information, sales data
- **Production**: Manufacturing data, work orders
- **Review**: Annually
- **Access**: Department + relevant cross-functional users

#### PUBLIC (Low Sensitivity)
- **Public**: Company announcements, shared resources
- **Review**: As needed
- **Access**: All employees (read-only)

### Common Patterns to Investigate

#### Pattern 1: Admin with Department Role
```
User: foresta
Groups: AdminIT, Sellers
Concern: Mixing administrative and operational roles
Risk: Blurred separation of duties
Recommendation: Consider separate admin and user accounts
```

#### Pattern 2: User in Multiple Departments
```
User: birisd
Groups: AdminIT, Employee
Concern: Why is admin also in basic Employee group?
Risk: May indicate misconfiguration
Recommendation: Remove from Employee (AdminIT has broader access)
```

#### Pattern 3: FullControl for Non-Admin
```
User: [username]
Groups: Accounting
Rights: FullControl
Concern: Department user shouldn't have FullControl
Risk: Can change permissions, delete critical data
Recommendation: Change to ReadWriteDelete
```

#### Pattern 4: Service Account with User Access
```
User: serviceaccount
Groups: AdminIT
Concern: Service account in admin group
Risk: Potential security vulnerability if compromised
Recommendation: Create dedicated service account group with limited permissions
```

---

## Common Tasks

### Task 1: Find All Users Who Can Access Specific Folder

**Method 1: Use Web Report**
1. Open AccessControl_Report.html
2. Go to "By Folder" tab
3. Find folder (e.g., "Accounting")
4. Review "Users" column for complete list

**Method 2: Use CSV**
```powershell
# Import CSV and filter by folder
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.FolderName -eq "Accounting" } | 
    Select-Object Username, FirstName, LastName, Rights | 
    Format-Table
```

**Method 3: Use PowerShell**
```powershell
# Query ADConfiguration.json directly
$config = Get-Content "..\ADConfiguration.json" -Raw | ConvertFrom-Json
$folder = $config.fileServerConfiguration.folders | Where-Object { $_.path -eq "Accounting" }
$folder.permissions | ForEach-Object {
    $groupName = $_.group
    $users = $config.users | Where-Object { $_.groups -contains $groupName -and $_.enabled }
    $users | Select-Object username, firstName, lastName
}
```

### Task 2: Find All Folders a Specific User Can Access

**Method 1: Use Web Report**
1. Open AccessControl_Report.html
2. Go to "By User" tab
3. Use search box to find user (e.g., "foresta")
4. Review "FoldersAccessed" column

**Method 2: Use CSV**
```powershell
# Import and filter by user
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.Username -eq "foresta" } | 
    Select-Object FolderName, Rights, GroupName | 
    Format-Table
```

### Task 3: Add New User to Configuration

**Step 1: Edit ADConfiguration.json**
```json
{
  "username": "new.user",
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@yourdomain.com",
  "groups": ["Accounting"],  // Department group
  "enabled": true
}
```

**Step 2: Regenerate Reports**
```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
.\Generate-AccessControlReport.ps1
```

**Step 3: Verify**
1. Open AccessControl_Report.html → "By User" tab
2. Search for "new.user"
3. Verify folder access shows "Accounting" folder

**Step 4: Deploy to AD**
```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript"
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"
```

### Task 4: Remove User from Group

**Step 1: Edit ADConfiguration.json**
```json
{
  "username": "foresta",
  "groups": ["AdminIT"],  // Removed "Sellers"
  "enabled": true
}
```

**Step 2: Regenerate Reports**
```powershell
.\Generate-AccessControlReport.ps1
```

**Step 3: Compare Before/After**
```powershell
# Check old report (save first)
# OLD: foresta - 9 folders (AdminIT + Sellers)
# NEW: foresta - 9 folders (AdminIT only - still has all access due to AdminIT)
```

**Step 4: Deploy**
```powershell
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"
```

### Task 5: Add New Folder with Permissions

**Step 1: Edit ADConfiguration.json**
```json
{
  "path": "Legal",
  "description": "Legal documents and contracts",
  "permissions": [
    {
      "group": "AdminIT",
      "rights": ["FullControl"],
      "applyToChildren": true
    },
    {
      "group": "Management",
      "rights": ["Read", "Write", "Modify", "Delete"],
      "applyToChildren": true
    }
  ]
}
```

**Step 2: Regenerate Reports**
```powershell
.\Generate-AccessControlReport.ps1
.\Generate-PermissionGraphics.ps1
```

**Step 3: Verify**
1. AccessControl_Report.html → "By Folder" tab → see new "Legal" folder
2. 03_FileServerPermissions.html → see Legal folder in diagram

**Step 4: Create Folder and Apply Permissions**
```powershell
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json" -CreateFolders
```

### Task 6: Export Reports for Management Review

**Export All Data**
```powershell
# Create review package
$date = Get-Date -Format "yyyy-MM-dd"
$reviewPath = ".\Management_Review_$date"
New-Item -ItemType Directory -Path $reviewPath

# Copy reports
Copy-Item "AccessControl_Report.html" $reviewPath
Copy-Item "AccessControl_*.csv" $reviewPath
Copy-Item "index.html" $reviewPath
Copy-Item "0*_*.html" $reviewPath

# Compress to ZIP
Compress-Archive -Path $reviewPath -DestinationPath "Management_Review_$date.zip"
```

**Email Template**:
```
Subject: Access Control Review - [Date]

Hi Management Team,

Please review the attached access control reports for our Active Directory and file server permissions.

Key items for your attention:
1. By Folder tab - Review users who can access your department folders
2. Cleanup Recommendations - Priority items requiring your approval
3. By User tab - Identify any users with excessive access (RED rows)

Please respond by [deadline] with:
- Users to remove from your department folder
- Any access level changes needed
- Confirmation of sensitive folder access

The interactive HTML report can be opened in any web browser.

Best regards,
IT Department
```

### Task 7: Compare Before/After Cleanup

**Save Pre-Cleanup Baseline**
```powershell
$date = Get-Date -Format "yyyy-MM-dd"
$baselinePath = ".\Baseline_$date"
New-Item -ItemType Directory -Path $baselinePath
Copy-Item "AccessControl_*.csv" $baselinePath
Copy-Item "AccessControl_Report.html" $baselinePath
```

**After Cleanup - Generate Comparison Report**
```powershell
# Import both user summaries
$before = Import-Csv ".\Baseline_$date\AccessControl_UserSummary.csv"
$after = Import-Csv ".\AccessControl_UserSummary.csv"

# Find users with reduced access
$improvements = foreach ($user in $after) {
    $oldAccess = ($before | Where-Object { $_.Username -eq $user.Username }).TotalFoldersAccess
    $newAccess = $user.TotalFoldersAccess
    
    if ($oldAccess -gt $newAccess) {
        [PSCustomObject]@{
            Username = $user.Username
            BeforeAccess = $oldAccess
            AfterAccess = $newAccess
            Reduction = $oldAccess - $newAccess
            Status = "Improved"
        }
    }
}

$improvements | Format-Table
$improvements | Export-Csv "Cleanup_ImprovementReport.csv" -NoTypeInformation
```

### Task 8: Find Inactive Users with Access

**Query for accounts not logged in recently**
```powershell
# Get AD user last logon dates
$users = Import-Csv .\AccessControl_UserSummary.csv

$inactiveWithAccess = foreach ($user in $users) {
    try {
        $adUser = Get-ADUser -Identity $user.Username -Properties LastLogonDate -ErrorAction Stop
        
        if ($adUser.LastLogonDate -lt (Get-Date).AddDays(-90)) {
            [PSCustomObject]@{
                Username = $user.Username
                LastLogon = $adUser.LastLogonDate
                FoldersAccess = $user.TotalFoldersAccess
                DaysSinceLogon = ((Get-Date) - $adUser.LastLogonDate).Days
            }
        }
    }
    catch {
        Write-Warning "User $($user.Username) not found in AD"
    }
}

$inactiveWithAccess | Sort-Object DaysSinceLogon -Descending | Format-Table
```

**Recommendation**: Disable accounts inactive >90 days, remove from groups after 180 days.

---

## Troubleshooting

### Issue 1: AccessControl_Report.html Shows Zero Users

**Symptoms**:
- Report opens but shows 0 total users
- All folder summaries show 0 users
- Detailed report tab is empty

**Causes**:
1. ADConfiguration.json path incorrect
2. All users have `"enabled": false`
3. No users assigned to any groups
4. JSON parsing error

**Solutions**:
```powershell
# Verify config file exists
Test-Path "..\ADConfiguration.json"

# Check for enabled users
$config = Get-Content "..\ADConfiguration.json" -Raw | ConvertFrom-Json
$config.users | Where-Object { $_.enabled } | Measure-Object
# Should show 47 users

# Verify users have groups
$config.users | Where-Object { $_.enabled -and $_.groups.Count -gt 0 } | Measure-Object

# Regenerate with explicit path
.\Generate-AccessControlReport.ps1 -ConfigFilePath "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\ADConfiguration.json"
```

### Issue 2: CSV Files Won't Open in Excel

**Symptoms**:
- Double-clicking CSV opens in Notepad
- Special characters appear garbled
- Excel shows import errors

**Causes**:
1. UTF-8 encoding not recognized by Excel
2. CSV not associated with Excel
3. Regional settings mismatch (comma vs semicolon)

**Solutions**:
```powershell
# Open in Excel explicitly
Start-Process "excel.exe" -ArgumentList """$PWD\AccessControl_DetailedReport.csv"""

# Convert to Excel format
$data = Import-Csv .\AccessControl_DetailedReport.csv
$data | Export-Excel -Path "AccessControl_DetailedReport.xlsx" -AutoSize

# Or export with Excel-friendly encoding
$data | Export-Csv "AccessControl_DetailedReport.csv" -NoTypeInformation -Encoding UTF8
```

### Issue 3: Permission Diagrams Too Small

**Symptoms**:
- Diagrams appear tiny in browser
- Text is unreadable
- Cannot see full diagram

**Status**: ✅ **FIXED** - Diagrams now display full-width

**If issue persists**:
```powershell
# Re-run the fix script
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
$files = Get-ChildItem -Filter "*_*.html"
foreach ($file in $files) { 
    $c = Get-Content $file.FullName -Raw
    $c = $c -replace 'max-width: 1400px;', 'margin: 0;'
    $c = $c -replace 'useMaxWidth: true', 'useMaxWidth: false'
    $c | Out-File $file.FullName -Encoding UTF8
}
```

**Browser workarounds**:
- Use Ctrl + (plus) to zoom in
- Print to PDF for better viewing
- Use browser developer tools to adjust CSS

### Issue 4: "D: Drive Not Found" Warnings

**Symptoms**:
- PowerShell shows "Path 'D:\SharedData\...' not found"
- Script continues but shows warnings

**Causes**:
- D: drive doesn't exist on this machine
- Script validating paths before folder creation

**Impact**: ⚠️ **Non-fatal** - reports still generate correctly

**Solutions**:
1. **If D: drive exists on file server**: Ignore warnings - reports are still valid
2. **If running on workstation**: Normal behavior - file server paths won't exist locally
3. **To suppress warnings**:
```powershell
.\Generate-AccessControlReport.ps1 -WarningAction SilentlyContinue
```

### Issue 5: Missing Groups in AD

**Symptoms**:
- Cleanup recommendations show "Missing AD Groups"
- 4 groups flagged: Accounting, HR, Engineering, Buyer
- `existsInAD: false` in configuration

**Status**: ⚠️ **Expected** - Groups defined in config but not yet created in AD

**Solution**: Create the groups
```powershell
# Create missing security groups
$groups = @("Accounting", "HR", "Engineering", "Buyer")
$ouPath = "OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local"

foreach ($groupName in $groups) {
    New-ADGroup -Name $groupName `
                -GroupScope Global `
                -GroupCategory Security `
                -Path $ouPath `
                -Description "Department access group"
}

# Update configuration
# Edit ADConfiguration.json - set existsInAD: true for each group
# Set adGroupName to match group name

# Regenerate reports
.\Generate-AccessControlReport.ps1
```

### Issue 6: Script Won't Run - Execution Policy

**Symptoms**:
- "File cannot be loaded because running scripts is disabled"
- PowerShell script won't execute

**Causes**:
- PowerShell execution policy set to Restricted

**Solutions**:
```powershell
# Check current policy
Get-ExecutionPolicy

# Option 1: Run with bypass (recommended)
powershell -ExecutionPolicy Bypass -File .\Generate-AccessControlReport.ps1

# Option 2: Set policy for current user (one-time)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Option 3: Unblock script file
Unblock-File .\Generate-AccessControlReport.ps1
```

### Issue 7: Report Shows Different Data Than AD

**Symptoms**:
- AccessControl_Report.html shows users in groups they're not actually in
- AD group membership doesn't match report

**Cause**: **Reports show ADConfiguration.json, NOT live AD data**

**Important**: 
- Reports are generated from ADConfiguration.json
- This is the "planned" or "desired" state
- May differ from current AD state if scripts haven't been deployed

**To Sync**:
1. Deploy configuration to AD:
```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript"
.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"
```

2. Or update configuration to match AD:
```powershell
# Query AD for current state
Get-ADUser -Filter * -Properties MemberOf | ForEach-Object {
    # Update ADConfiguration.json with actual group memberships
}
```

### Issue 8: Diagram HTML Files Won't Open

**Symptoms**:
- Double-clicking HTML files opens in text editor
- Browser shows "Cannot display page"
- File association issue

**Solutions**:
```powershell
# Open in default browser
Start-Process "file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/AccessControl_Report.html"

# Or right-click → Open With → Choose browser

# Set default program for HTML files
# Settings → Apps → Default Apps → Choose default apps by file type → .html → Select browser
```

---

## File Reference

### Generated Files (ConfigurationFile/Graphic/)

| File | Type | Purpose | Rows/Content | Refresh |
|------|------|---------|--------------|---------|
| **Access Control Reports** |
| AccessControl_Report.html | Web | Interactive 4-tab dashboard | 4 tabs, 294 entries | After config changes |
| AccessControl_DetailedReport.csv | Data | Complete access entries | 294 rows | After config changes |
| AccessControl_UserSummary.csv | Data | Per-user access summary | 47 rows | After config changes |
| AccessControl_FolderSummary.csv | Data | Per-folder user lists | 9 rows | After config changes |
| AccessControl_CleanupRecommendations.csv | Guide | Priority action items | Variable | After config changes |
| **Permission Diagrams** |
| 01_UserGroupAssignments.html | Visual | User-to-group mappings | 47 users | After config changes |
| 01_UserGroupAssignments.mmd | Source | Mermaid diagram source | N/A | After config changes |
| 02_GroupHierarchy.html | Visual | Permission level tree | 4 levels | After config changes |
| 02_GroupHierarchy.mmd | Source | Mermaid diagram source | N/A | After config changes |
| 03_FileServerPermissions.html | Visual | Folder access rights | 9 folders | After config changes |
| 03_FileServerPermissions.mmd | Source | Mermaid diagram source | N/A | After config changes |
| 04_ComputerPermissions.html | Visual | Computer object permissions | 84 computers | After config changes |
| 04_ComputerPermissions.mmd | Source | Mermaid diagram source | N/A | After config changes |
| 05_SecurityRisks.html | Visual | Security concerns | 3 priority levels | After config changes |
| 05_SecurityRisks.mmd | Source | Mermaid diagram source | N/A | After config changes |
| 06_OverallFlow.html | Visual | Complete permission flow | System overview | After config changes |
| 06_OverallFlow.mmd | Source | Mermaid diagram source | N/A | After config changes |
| **Navigation & Scripts** |
| index.html | Web | Diagram navigation page | Links to 6 diagrams | After config changes |
| Generate-AccessControlReport.ps1 | Script | Creates access reports | N/A | Never overwritten |
| Generate-PermissionGraphics.ps1 | Script | Creates diagrams | N/A | Never overwritten |

### Source Files (ConfigurationFile/)

| File | Type | Purpose | Size | Update Frequency |
|------|------|---------|------|------------------|
| ADConfiguration.json | Config | Single source of truth | ~50KB | As needed |

### Documentation Files (Documentation/)

| File | Type | Purpose | Audience |
|------|------|---------|----------|
| USER_GUIDE.md | Guide | Complete usage documentation | All users |
| ACCESS_CONTROL_GUIDE.md | Guide | Detailed access control reference | IT staff |
| GRAPHICS_GUIDE.md | Guide | Diagram interpretation guide | All users |

### Project Root Files

| File | Type | Purpose | Usage |
|------|------|---------|-------|
| README.md | Overview | Project overview | First read |
| Configure-AzureAD.ps1 | Script | Deploy to Azure AD | Azure deployment |
| Configure-ServerAD.ps1 | Script | Deploy to on-premises AD | Server deployment |
| Configure-GroupPolicies.ps1 | Script | Create GPOs | Policy deployment |

---

## Quick Reference Card

### Daily Tasks
```powershell
# Check who can access folder
# Open: AccessControl_Report.html → By Folder tab → Find folder name

# Check what user can access
# Open: AccessControl_Report.html → By User tab → Search for username

# Export data for manager
# Send: AccessControl_FolderSummary.csv (per folder)
# Or: AccessControl_UserSummary.csv (per user)
```

### Weekly Tasks
```powershell
# Review new user access
# Open: AccessControl_Report.html → By User tab → Sort by TotalFoldersAccess

# Check for over-permissioned users
# Look for RED rows (7+ folders) in By User tab
```

### Monthly Tasks
```powershell
# Regenerate all reports
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
.\Generate-AccessControlReport.ps1
.\Generate-PermissionGraphics.ps1

# Review cleanup recommendations
# Open: AccessControl_Report.html → Cleanup Recommendations tab
```

### Configuration Changes
```powershell
# 1. Edit: ConfigurationFile\ADConfiguration.json
# 2. Regenerate: .\Generate-AccessControlReport.ps1
# 3. Verify: Open AccessControl_Report.html
# 4. Deploy: ..\Configure-ServerAD.ps1 -ConfigFilePath "..\ADConfiguration.json"
```

### Emergency Access Checks
```powershell
# Who can access sensitive folder RIGHT NOW?
Import-Csv .\AccessControl_DetailedReport.csv | 
    Where-Object { $_.FolderName -in @("Accounting","HR","IT") } | 
    Select-Object FolderName, Username, Rights | 
    Format-Table -GroupBy FolderName
```

---

## Summary

### System Capabilities

✅ **Single Source of Truth**: All data from ADConfiguration.json  
✅ **Visual Diagrams**: 6 interactive Mermaid diagrams  
✅ **Access Reports**: 294 user-folder-permission entries  
✅ **Cleanup Guidance**: Prioritized recommendations  
✅ **Export Options**: CSV files for Excel analysis  
✅ **Manager Review**: Ready-to-send reports  
✅ **Audit Trail**: Historical comparison capability  
✅ **Refresh Capability**: Regenerate in seconds  

### Files Created

- 📊 **1** Interactive dashboard (AccessControl_Report.html)
- 📈 **6** Visual diagrams (01-06 .html files)
- 📄 **4** CSV exports (Detailed, User Summary, Folder Summary, Cleanup)
- 📝 **6** Diagram source files (.mmd)
- 🏠 **1** Navigation page (index.html)
- **Total**: 18 files generated from single configuration

### Key Benefits

1. **Clarity**: See exactly who can access what
2. **Control**: Identify over-permissioned users
3. **Compliance**: Complete audit trail
4. **Efficiency**: Regenerate reports in seconds
5. **Communication**: Ready-to-send manager reports
6. **Security**: Identify and prioritize risks

---

**For additional help, see**:
- [ACCESS_CONTROL_GUIDE.md](ACCESS_CONTROL_GUIDE.md) - Detailed access control documentation
- [GRAPHICS_GUIDE.md](GRAPHICS_GUIDE.md) - Visual diagram interpretation
- [README.md](../README.md) - Project overview and AD deployment

**Report Issues**: Contact IT Department  
**Last Updated**: December 22, 2025
