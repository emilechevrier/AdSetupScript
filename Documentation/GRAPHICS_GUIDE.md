# Permission Graphics System - Visual Diagram Guide

**Last Updated**: December 22, 2025  
**Version**: 1.0

---

## Overview

This guide explains the 6 interactive Mermaid diagrams created from ADConfiguration.json to visualize Active Directory permissions and access control.

### Quick Access

**Diagram Navigation Page**:
```
file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/index.html
```

**Individual Diagrams**:
- 01_UserGroupAssignments.html - User-to-group relationships
- 02_GroupHierarchy.html - Permission level tree
- 03_FileServerPermissions.html - Folder access rights
- 04_ComputerPermissions.html - Computer object permissions
- 05_SecurityRisks.html - Security concerns and priorities
- 06_OverallFlow.html - Complete system overview

---

## Diagram 1: User-Group Assignments

### Purpose
Shows which users belong to which security groups, organized by primary group membership.

### What You See
```
AdminIT Group (21 users)
├── Administrator
├── foresta (also in Sellers)
├── viaur
├── ouspenskif
└── [17 more users]

Sellers Group (5 users)
├── foresta (also in AdminIT)
├── chagnong (also in AdminIT)
└── [3 more users]

Management Group (3 users)
├── avilap (also in AdminIT)
├── solanoe (also in AdminIT)
└── gestionprojets

Employee Group (14 users)
├── mirons
├── stefani
└── [12 more users]

[Continue for all 11 groups]
```

### Key Insights

**AdminIT Group (21 users)**:
- Largest group
- Has FullControl to all 9 folders
- Includes some users with dual roles (Sales, Management)
- Review question: Do all 21 users need full admin rights?

**Dual Membership Users**:
- foresta: AdminIT + Sellers
- chagnong: AdminIT + Sellers
- beaudryc: AdminIT + Sellers
- chagnond: AdminIT + Sellers
- birisd: AdminIT + Employee
- dubec: AdminIT + Employee
- avilap: AdminIT + Management
- solanoe: AdminIT + Management
- And more...

**Empty Groups** (no members yet):
- Accounting (group exists in config, needs users)
- HR (group exists in config, needs users)
- Engineering (group exists in config, needs users)
- Buyer (group exists in config, needs users)

### How to Use

1. **Identify group distribution**: See if users are in appropriate groups
2. **Find dual memberships**: Locate users in multiple groups (marked "also in")
3. **Check for empty groups**: Groups with no members need user assignments
4. **Plan organizational changes**: See which users to move between groups

### Actions to Take

- **Review AdminIT members**: Verify all 21 users need full admin access
- **Separate operational from admin roles**: Consider moving sales staff to Sellers-only
- **Remove redundant memberships**: Users in AdminIT don't need Employee group
- **Populate empty groups**: Assign users to Accounting, HR, Engineering, Buyer

---

## Diagram 2: Group Hierarchy

### Purpose
Displays the permission structure from highest (Administrator) to lowest (Basic) access levels.

### What You See
```
Active Directory Permission Hierarchy

Administrator Level (Highest Privileges)
└── AdminIT
    - Permission: FullControl
    - Computer Rights: GenericAll, WriteDacl, WriteOwner
    - Members: 21 users

Power User Level (Elevated Permissions)
├── IT
│   - Permission: ReadWriteDelete + ExtendedRight
│   - Computer Rights: ReadProperty, WriteProperty, CreateChild, DeleteChild, ExtendedRight
│   - Members: 3 users
├── Management
│   - Permission: ReadWriteDelete
│   - Computer Rights: ReadProperty, WriteProperty, GenericRead
│   - Members: 3 users
└── ProductionManagement
    - Permission: ReadWriteDelete
    - Computer Rights: ReadProperty, WriteProperty, GenericRead
    - Members: 1 user

Standard User Level (Department Access)
├── Accounting
│   - Permission: ReadWriteDelete
│   - Folders: Accounting
│   - Members: 0 (group not created yet)
├── Sellers
│   - Permission: ReadWriteDelete
│   - Folders: Sales
│   - Members: 5 users
├── HR
│   - Permission: ReadWriteDelete
│   - Folders: HR
│   - Members: 0 (group not created yet)
├── Engineering
│   - Permission: ReadWriteDelete
│   - Folders: Engineering
│   - Members: 0 (group not created yet)
├── Buyer
│   - Permission: ReadWriteDelete
│   - Folders: Purchasing
│   - Members: 0 (group not created yet)
└── Machinist
    - Permission: ReadModify (no delete)
    - Folders: Production
    - Members: 2 users

Basic Level (Lowest Privileges)
└── Employee
    - Permission: Read only
    - Folders: Public (read-only)
    - Members: 14 users
```

### Key Insights

**Permission Levels Explained**:

1. **Administrator Level** (AdminIT):
   - Complete control over all resources
   - Can change permissions, take ownership
   - Full access to all 9 folders
   - 21 users currently at this level

2. **Power User Level** (IT, Management, ProductionManagement):
   - Can create, modify, delete files
   - Limited AD administrative rights
   - Cross-departmental access in some cases
   - 7 users total at this level

3. **Standard User Level** (Department groups):
   - Full control within their department folders
   - Cannot change permissions or take ownership
   - Department-specific access only
   - 7 users total (5 Sellers + 2 Machinist)

4. **Basic Level** (Employee):
   - Read-only access to Public folder
   - Cannot create, modify, or delete
   - Lowest privilege level
   - 14 users at this level

### How to Use

1. **Understand permission model**: See the hierarchy from admin to basic user
2. **Plan user assignments**: Determine appropriate level for new users
3. **Review privilege escalation**: Ensure users aren't over-permissioned
4. **Design group policies**: Apply GPO restrictions based on level

### Actions to Take

- **Reduce AdminIT members**: Move department users to appropriate standard level
- **Create missing groups**: Populate Accounting, HR, Engineering, Buyer
- **Verify power users**: Confirm IT, Management, ProductionManagement need elevated access
- **Check basic users**: Ensure Employee group has appropriate members

---

## Diagram 3: File Server Permissions

### Purpose
Shows folder structure on D:\SharedData with group access rights for each folder.

### What You See
```
D:\SharedData (File Server)

├── Accounting (Financial records)
│   ├── AdminIT: FullControl
│   └── Accounting: ReadWriteDelete (group not created yet)
│
├── Sales (Sales data and customer information)
│   ├── AdminIT: FullControl
│   ├── Sellers: ReadWriteDelete
│   └── Management: Read (oversight)
│
├── HR (Employee data)
│   ├── AdminIT: FullControl
│   └── HR: ReadWriteDelete (group not created yet)
│
├── Management (Business data and reports)
│   ├── AdminIT: FullControl
│   └── Management: ReadWriteDelete
│
├── Engineering (Projects and technical docs)
│   ├── AdminIT: FullControl
│   ├── Engineering: ReadWriteDelete (group not created yet)
│   └── Management: Read (oversight)
│
├── IT (System files and documentation)
│   ├── AdminIT: FullControl
│   └── IT: ReadWriteDelete
│
├── Production (Manufacturing data)
│   ├── AdminIT: FullControl
│   ├── ProductionManagement: ReadWriteDelete
│   └── Machinist: ReadModify (no delete)
│
├── Purchasing (Procurement and vendor info)
│   ├── AdminIT: FullControl
│   ├── Buyer: ReadWriteDelete (group not created yet)
│   └── Management: Read (oversight)
│
└── Public (Shared files for all employees)
    ├── AdminIT: FullControl
    └── Employee: Read
```

### Key Insights

**Sensitive Folders** (Require extra security):
- **Accounting**: Financial data - 21 users currently (all AdminIT)
- **HR**: Employee personal information - 21 users currently (all AdminIT)
- **IT**: System configurations - 24 users (AdminIT + IT support)

**Cross-Department Access**:
- **Management** has read access to: Sales, Engineering, Purchasing (oversight role)
- All department folders have **AdminIT** FullControl

**Missing Department Groups**:
- Accounting folder: Waiting for Accounting group creation
- HR folder: Waiting for HR group creation
- Engineering folder: Waiting for Engineering group creation
- Purchasing folder: Waiting for Buyer group creation

**Currently**: Only AdminIT has access to these 4 folders (21 users each)

### How to Use

1. **Verify folder permissions**: Check if access rights match business requirements
2. **Identify sensitive data**: Focus on Accounting, HR, IT folders
3. **Plan new folders**: Use this structure as template
4. **Review inheritance**: All permissions set to applyToChildren: true

### Actions to Take

- **Create missing groups**: Enable department-specific access (not just AdminIT)
- **Review AdminIT access**: Consider limiting AdminIT to IT folder only
- **Implement folder owners**: Assign department managers as folder owners
- **Add folder auditing**: Enable file access logging on sensitive folders

---

## Diagram 4: Computer Permissions

### Purpose
Shows Active Directory computer object permissions across 84 domain computers.

### What You See
```
84 Domain Computers

Standard Permission Assignments:

AdminIT (21 users):
├── GenericAll (complete control)
└── CreateChild, Self, WriteProperty, ExtendedRight, Delete, GenericRead, WriteDacl, WriteOwner

Management (3 users):
├── ReadProperty, WriteProperty
└── GenericRead

Sellers (5 users):
├── ReadProperty, WriteProperty
└── CreateChild, DeleteChild

IT (3 users):
├── ReadProperty, WriteProperty
├── CreateChild, DeleteChild
└── ExtendedRight

ProductionManagement (1 user):
├── ReadProperty, WriteProperty
└── GenericRead

Machinist (2 users):
├── ReadProperty, WriteProperty
└── GenericRead

Employee (14 users):
├── GenericRead
└── ReadProperty

Standalone Permissions (System and Built-in):
├── NT AUTHORITY\SELF: CreateChild, DeleteChild, ReadProperty, WriteProperty
├── NT AUTHORITY\SYSTEM: GenericAll
├── NT AUTHORITY\Authenticated Users: GenericRead
├── Everyone: ExtendedRight (SECURITY RISK)
├── Pre-Windows 2000 Compatible Access: ReadProperty, GenericRead, ListChildren (1,092 duplicates)
├── Exchange Enterprise Servers: GenericRead, WriteDacl, WriteProperty (504 entries - verify if needed)
└── [Many more built-in permissions]
```

### Key Insights

**Permission Distribution**:
- **AdminIT**: Complete control over all 84 computers
- **IT Support**: Can manage computer objects (appropriate)
- **Department Groups**: Basic read/write for their computers
- **Employee**: Read-only access to computer properties

**Computer Permissions vs File Permissions**:
- Computer permissions = Active Directory computer objects (who can manage workstations in AD)
- File permissions = Folder access on file server (who can access shared folders)
- Different permission sets, different purposes

**Security Concerns** (from ADConfiguration.json cleanupRecommendations):
- **Everyone** group has ExtendedRight on all computers (84 × ExtendedRight = CRITICAL RISK)
- **Pre-Windows 2000 Compatible Access**: 1,092 duplicate entries (HIGH priority)
- **Exchange Enterprise Servers**: 504 permission entries (HIGH priority - verify if in use)
- **Domain Admins**: 546 duplicate WriteProperty entries (HIGH priority - consolidation needed)

### How to Use

1. **Understand computer management**: See who can manage workstations in AD
2. **Review excessive permissions**: Check if non-IT groups need computer rights
3. **Identify security risks**: Focus on Everyone group and legacy permissions
4. **Plan permission cleanup**: See directoryAccess.md for detailed cleanup steps

### Actions to Take

- **Remove Everyone permissions**: Critical security risk (run scriptAction from ADConfiguration.json)
- **Review Exchange permissions**: Remove if Exchange is decommissioned (504 entries)
- **Consolidate duplicates**: Remove redundant Domain Admin entries (546 entries)
- **Limit computer rights**: Only IT staff should manage AD computer objects

### Related Documentation

See **ADConfiguration.json** `cleanupRecommendations` for detailed computer permission cleanup:
```powershell
$config = Get-Content "..\..\ConfigurationFile\ADConfiguration.json" -Raw | ConvertFrom-Json
$config.permissionTemplates.cleanupRecommendations | Where-Object { $_.category -match 'Computer|Permission' }
```

**Priorities**:
- CRITICAL: Everyone ExtendedRight (84 computers, immediate action)
- HIGH: Pre-Windows 2000 Access (1,092 duplicates)
- HIGH: Domain Admins duplicates (546 entries)
- HIGH: Exchange permissions (504 entries)
- MEDIUM: Individual user permissions (5 users, 42 entries)

---

## Diagram 5: Security Risks

### Purpose
Highlights potential security concerns with prioritized recommendations.

### What You See
```
Security Risk Assessment

CRITICAL Priority (Immediate Action):
├── Everyone Group - ExtendedRight on All Computers
│   Impact: 84 computers affected
│   Risk: Unrestricted extended rights for all users
│   Action: Remove Everyone group permissions immediately
│   Reference: ADConfiguration.json → cleanupRecommendations[0].scriptAction
│
└── Missing AD Groups
    Impact: 4 folders with AdminIT-only access
    Risk: Over-permissioned access to sensitive folders
    Action: Create Accounting, HR, Engineering, Buyer groups
    Affected Folders: Accounting, HR, Engineering, Purchasing

HIGH Priority (Address Within 1 Week):
├── Exchange Enterprise Servers Permissions
│   Duplicates: 504 permission entries
│   Risk: Unnecessary legacy Exchange permissions
│   Action: Verify Exchange is still in use, remove if not needed
│   Reference: ADConfiguration.json → cleanupRecommendations[3].scriptAction
│
├── Pre-Windows 2000 Compatible Access
│   Duplicates: 1,092 permission entries across computers
│   Risk: Legacy compatibility may not be needed
│   Action: Review if legacy access required, remove if not
│   Reference: ADConfiguration.json → cleanupRecommendations[1].scriptAction
│
├── 21 Users with FullControl to All Folders
│   Impact: AdminIT group has unlimited access
│   Risk: No separation of duties for sensitive folders
│   Action: Separate IT admins from department admins
│   Affected Users: All AdminIT members
│
└── Service Accounts in AdminIT
    Impact: serviceaccount, adminautomate, adminited
    Risk: Compromised service account = full admin access
    Action: Create dedicated service account group with limited permissions

MEDIUM Priority (Address Within 1 Month):
├── Domain Admins Duplicate Permissions
│   Duplicates: 546 WriteProperty entries
│   Risk: Permission bloat, management overhead
│   Action: Consolidate duplicate permission entries
│   Reference: ADConfiguration.json → cleanupRecommendations[2].scriptAction
│
├── SBS Folder Operators Permissions
│   Duplicates: 168 permission entries
│   Risk: Small Business Server may be legacy/obsolete
│   Action: Verify SBS is still in use, remove if not needed
│   Reference: ADConfiguration.json → cleanupRecommendations[6].scriptAction
│
├── Users with Dual Group Memberships
│   Impact: 14 users in both AdminIT and department groups
│   Examples: foresta (AdminIT+Sellers), birisd (AdminIT+Employee)
│   Risk: Unclear separation of roles
│   Action: Separate admin and operational roles
│
└── Machine Service Accounts with User-like Access
    Impact: MasterCAM-1, MasterCAM-2, IWAM_SERVER, SBS_STS_Worker
    Risk: Service accounts in user groups (Machinist, IT)
    Action: Create machine account OUs, apply separate policies
```

### Priority Definitions

**CRITICAL**: Fix today
- Immediate security threat
- Data exposure risk
- Compliance violation

**HIGH**: Fix this week
- Significant security concern
- Potential data exposure
- Audit finding

**MEDIUM**: Fix this month
- Security best practice
- Management overhead
- Technical debt

### Risk Impact

| Risk | Affected Systems | Users Impacted | Data Exposure |
|------|-----------------|----------------|---------------|
| Everyone ExtendedRight | 84 computers | All domain users | AD computer objects |
| Missing AD Groups | 4 folders | 21 AdminIT users | Financial, HR, Engineering, Purchasing data |
| Exchange Permissions | 84 computers | Exchange group | AD computer objects |
| Pre-Win2K Access | 84 computers | Legacy group | AD read access |
| AdminIT Over-Permission | 9 folders | 21 users | All shared data |
| Service Accounts | All systems | 3 accounts | Complete domain |
| Domain Admin Duplicates | 84 computers | Domain Admins | AD objects |
| SBS Permissions | 84 computers | SBS group | AD objects |

### How to Use

1. **Start with CRITICAL**: Fix today (Everyone permissions, missing groups)
2. **Schedule HIGH items**: Plan for this week (Exchange, legacy access, AdminIT separation)
3. **Plan MEDIUM items**: Schedule for monthly maintenance
4. **Track progress**: Export to CSV, create task list
5. **Re-scan monthly**: Regenerate to verify fixes

### Actions to Take

**View all cleanup actions in ADConfiguration.json**:
```powershell
$config = Get-Content "..\ADConfiguration.json" -Raw | ConvertFrom-Json
$config.permissionTemplates.cleanupRecommendations | 
    Sort-Object Priority | 
    Format-Table Priority, Category, Issue, Recommendation -Wrap
```

**Today** (CRITICAL Priority):
```powershell
# Get CRITICAL actions from config
$config.permissionTemplates.cleanupRecommendations | 
    Where-Object { $_.priority -eq "CRITICAL" }

# Create missing AD groups (from config scriptAction)
$groups = @('Accounting','HR','Engineering','Buyer')
$ouPath = 'OU=Security Groups,OU=MyBusiness,DC=controlgmc,DC=local'
foreach ($g in $groups) { 
    New-ADGroup -Name $g -GroupScope Global -GroupCategory Security -Path $ouPath
}
```

**This Week** (HIGH Priority):
```powershell
# Get HIGH priority actions from config
$config.permissionTemplates.cleanupRecommendations | 
    Where-Object { $_.priority -eq "HIGH" } |
    Select-Object Category, Issue, ScriptAction
```

**This Month** (MEDIUM Priority):
```powershell
# Get MEDIUM priority actions from config
$config.permissionTemplates.cleanupRecommendations | 
    Where-Object { $_.priority -eq "MEDIUM" } |
    Select-Object Category, Issue, Recommendation
```

---

## Diagram 6: Overall Flow

### Purpose
Shows the complete permission flow from Active Directory through users, groups, and resources.

### What You See
```
Complete Active Directory Permission Flow

┌─────────────────────────────────────────┐
│     Active Directory Domain             │
│        CONTROLGMC.local                 │
└─────────────────┬───────────────────────┘
                  │
    ┌─────────────┴────────────────┐
    │                              │
    ▼                              ▼
┌─────────────┐              ┌──────────────┐
│   Users     │              │   Computers  │
│  47 enabled │              │  84 domain   │
└──────┬──────┘              └──────────────┘
       │
       │ Group Membership
       │
       ▼
┌─────────────────────────────────────────┐
│         Security Groups (11)             │
├─────────────────────────────────────────┤
│ AdminIT (21 users)                      │
│ Sellers (5 users)                       │
│ Management (3 users)                    │
│ IT (3 users)                            │
│ Employee (14 users)                     │
│ ProductionManagement (1 user)           │
│ Machinist (2 users)                     │
│ Accounting (0 users - not created)     │
│ HR (0 users - not created)              │
│ Engineering (0 users - not created)     │
│ Buyer (0 users - not created)           │
└───────────┬─────────────────────────────┘
            │
            │ Group-Based Access Control
            │
     ┌──────┴────────┬───────────────────┐
     │               │                   │
     ▼               ▼                   ▼
┌──────────┐  ┌──────────────┐  ┌──────────────┐
│ Computer │  │ File Server  │  │ Applications │
│ Perms    │  │    Access    │  │  & Services  │
└──────────┘  └──────────────┘  └──────────────┘
│ AdminIT  →  │ D:\SharedData│  │ Email, CRM,  │
│   Full   │  ├──────────────┤  │ ERP, etc.    │
│          │  │ Accounting   │  │              │
│ IT       →  │ Sales        │  │ Access based │
│ Extended │  │ HR           │  │ on group     │
│          │  │ Management   │  │ membership   │
│ Dept     →  │ Engineering  │  └──────────────┘
│ Standard │  │ IT           │
│          │  │ Production   │
│ Employee →  │ Purchasing   │
│   Read   │  │ Public       │
└──────────┘  └──────────────┘

Permission Inheritance Flow:
User → Groups → Resources
├── User assigned to one or more security groups
├── Groups have defined permissions (Read, Modify, FullControl)
├── Resources check group membership for access
└── Permissions applied based on highest privilege group

Example Flow:
foresta (user)
  → Member of: AdminIT, Sellers
    → AdminIT grants: FullControl to all 9 folders, GenericAll to 84 computers
    → Sellers grants: ReadWriteDelete to Sales folder (redundant due to AdminIT)
  → Net result: FullControl everywhere (AdminIT takes precedence)
```

### Key Insights

**Data Flow**:
1. **Users** exist in Active Directory
2. **Users** are assigned to **Groups**
3. **Groups** are granted permissions to **Resources**
4. **Users** access **Resources** based on **Group** membership
5. Highest privilege group takes precedence

**Current State**:
- 47 enabled user accounts
- 11 security groups defined
- 7 groups exist in AD (Domain Admins, Ventes, gestion_cgmc, Remote Desktop Users, General, Users_CGMC, Users)
- 4 groups need creation (Accounting, HR, Engineering, Buyer)
- 84 domain computers
- 9 shared folders on D:\SharedData
- 294 access entries (user-folder-permission combinations)

**Permission Layers**:
1. **AD Object Permissions**: Who can manage users, computers, groups in Active Directory
2. **File Server Permissions**: Who can access shared folders (NTFS + Share permissions)
3. **Application Permissions**: Who can use business applications (based on group membership)

### How to Use

1. **Training tool**: Show new IT staff how AD permissions work
2. **Planning changes**: Understand impact of group membership changes
3. **Documenting system**: Explain to management or auditors
4. **Troubleshooting access**: Trace permission flow for specific user

### Example Scenarios

**Scenario 1: New employee joins Accounting department**
```
1. Create user account in AD
2. Add user to "Accounting" group (needs to be created first)
3. User automatically gets:
   - Read access to Public folder (via Accounting group config)
   - ReadWriteDelete access to Accounting folder (via group permissions)
4. User logs in and sees: \\server\SharedData\Accounting (read/write), \\server\SharedData\Public (read)
```

**Scenario 2: IT support member needs computer management rights**
```
1. User already exists
2. Add user to "IT" group
3. User automatically gets:
   - ReadWriteDelete to IT folder
   - Computer object management rights (CreateChild, DeleteChild, ExtendedRight)
   - No change to other folder access
4. User can now: Manage workstations in AD, access IT documentation folder
```

**Scenario 3: Sales manager needs read access to multiple departments**
```
Option 1 (Current - not ideal):
- Add to AdminIT group
- Gets FullControl to everything (excessive)

Option 2 (Better):
- Add to Management group
- Gets read access to Sales, Engineering, Purchasing
- Gets ReadWriteDelete to Management folder
- No access to sensitive HR, Accounting, IT folders
```

---

## Visualization Features

### Display Settings

All diagrams now feature **full-width display** (recent improvement):
- **Before**: Fixed 1400px max-width, constrained SVGs
- **After**: Full screen width, SVGs at natural size
- **Result**: Much more readable, text clearly visible

### Browser Features

**Zoom**:
- Ctrl + (plus) to zoom in
- Ctrl - (minus) to zoom out
- Ctrl + 0 (zero) to reset zoom

**Print to PDF**:
- File → Print → Save as PDF
- Full-page diagrams in PDF format
- Great for presentations and documentation

**View Source**:
- Right-click → View Page Source
- See Mermaid diagram code
- Learn diagram syntax

### Interactive Elements

**Clickable nodes** (in some browsers):
- Click on user/group nodes
- Highlight connected elements
- Trace permission paths

**Hover tooltips** (Mermaid feature):
- Hover over diagram elements
- See additional information
- Verify relationships

### Editing Diagrams

**Source Files** (.mmd):
- Each diagram has a .mmd source file
- Edit with any text editor
- Mermaid syntax (easy to learn)
- Regenerate HTML after editing

**Example**:
```mermaid
graph TD
    A[User] --> B[Group]
    B --> C[Resource]
    C --> D[Access Granted]
```

---

## Regenerating Diagrams

### When to Regenerate

- ✅ After editing ADConfiguration.json
- ✅ After adding/removing users or groups
- ✅ After changing group memberships
- ✅ After adding/removing folders
- ✅ Monthly for updated statistics

### How to Regenerate

```powershell
cd "C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic"
.\Generate-PermissionGraphics.ps1
```

### What Gets Updated

- All 6 .mmd source files
- All 6 .html rendered files
- index.html navigation page
- README.md statistics

**Time Required**: ~5-10 seconds

---

## File Locations

```
C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\Graphic\
├── index.html                           # Navigation page
├── 01_UserGroupAssignments.html         # User-group diagram
├── 01_UserGroupAssignments.mmd          # Source file
├── 02_GroupHierarchy.html               # Hierarchy diagram
├── 02_GroupHierarchy.mmd                # Source file
├── 03_FileServerPermissions.html        # File server diagram
├── 03_FileServerPermissions.mmd         # Source file
├── 04_ComputerPermissions.html          # Computer perms diagram
├── 04_ComputerPermissions.mmd           # Source file
├── 05_SecurityRisks.html                # Security risks diagram
├── 05_SecurityRisks.mmd                 # Source file
├── 06_OverallFlow.html                  # Overall flow diagram
├── 06_OverallFlow.mmd                   # Source file
└── Generate-PermissionGraphics.ps1      # Generation script
```

---

## Summary

### 6 Diagrams Created

1. ✅ **User-Group Assignments**: See user distribution across 11 groups
2. ✅ **Group Hierarchy**: Understand 4-level permission structure
3. ✅ **File Server Permissions**: Visualize 9 folder access rights
4. ✅ **Computer Permissions**: Review 84 computer object permissions
5. ✅ **Security Risks**: Prioritize security improvements
6. ✅ **Overall Flow**: Understand complete permission system

### Key Benefits

- **Visual clarity**: Complex permissions made easy to understand
- **Interactive**: Full-width display, zoom capability, print to PDF
- **Up-to-date**: Regenerate in seconds from ADConfiguration.json
- **Comprehensive**: Covers users, groups, folders, computers, security risks
- **Actionable**: Clear recommendations for improvements

### Next Steps

1. ✅ Review all 6 diagrams via index.html
2. ⏳ Address CRITICAL security risks (Everyone permissions, missing groups)
3. ⏳ Plan AdminIT separation (identify true IT admins)
4. ⏳ Create missing AD groups (Accounting, HR, Engineering, Buyer)
5. ⏳ Regenerate diagrams after changes to verify improvements

---

**For additional help, see**:
- [USER_GUIDE.md](USER_GUIDE.md) - Complete system documentation
- [ACCESS_CONTROL_GUIDE.md](ACCESS_CONTROL_GUIDE.md) - Detailed access reports
- [../README.md](../README.md) - Project overview

**Last Updated**: December 22, 2025
