# Documentation Index

**Last Updated**: December 22, 2025  
**Version**: 1.0

---

## 📚 Documentation Overview

This directory contains comprehensive documentation for the Active Directory Setup and Permission Management System.

---

## 📖 Available Guides

### 1. [USER_GUIDE.md](USER_GUIDE.md) - **START HERE**
**Complete system documentation** covering everything you need to know.

**Contents**:
- Overview & System Architecture
- Getting Started (open reports, explore diagrams)
- Permission Graphics System (6 visual diagrams explained)
- Access Control Reports (4-tab dashboard guide)
- How to Refresh Data (regenerate after changes)
- Cleanup Workflow (6-phase process)
- Interpreting the Reports (color codes, permission types)
- Common Tasks (find users, add/remove access, etc.)
- Troubleshooting (solutions to common issues)
- File Reference (complete file listing)

**Who Should Read**:
- ✅ IT Administrators
- ✅ System Administrators
- ✅ Help Desk Staff
- ✅ Department Managers
- ✅ Anyone managing AD permissions

**Time to Read**: 45-60 minutes for complete guide

---

### 2. [ACCESS_CONTROL_GUIDE.md](ACCESS_CONTROL_GUIDE.md)
**Detailed guide for access control reports and cleanup**.

**Contents**:
- What Was Created (5 report files explained)
- Data Source Confirmation (verifies ADConfiguration.json basis)
- Current Statistics (47 users, 9 folders, 294 access entries)
- How to Use for Cleanup (7-step process)
- Example Queries (PowerShell and web report examples)
- Regenerating After Changes
- File Locations

**Who Should Read**:
- ✅ IT Administrators performing cleanup
- ✅ Security Auditors
- ✅ Compliance Officers
- ✅ Department Managers reviewing access

**Time to Read**: 30-40 minutes

**Key Features**:
- Shows AccessControl_Report.html is based on current ADConfiguration.json
- Explains 294 access entries (how they're generated)
- Identifies over-permissioned users (21 users with AdminIT access)
- Details missing AD groups (Accounting, HR, Engineering, Buyer)
- Provides cleanup recommendations (sensitive folders, dual memberships)

---

### 3. [GRAPHICS_GUIDE.md](GRAPHICS_GUIDE.md)
**Visual diagram interpretation and usage guide**.

**Contents**:
- Diagram 1: User-Group Assignments (47 users across 11 groups)
- Diagram 2: Group Hierarchy (4 permission levels)
- Diagram 3: File Server Permissions (9 folders with access rights)
- Diagram 4: Computer Permissions (84 domain computers)
- Diagram 5: Security Risks (CRITICAL/HIGH/MEDIUM priorities)
- Diagram 6: Overall Flow (complete permission system)
- Visualization Features (full-width display, zoom, print)
- Regenerating Diagrams

**Who Should Read**:
- ✅ IT Staff needing visual understanding
- ✅ Management wanting high-level overview
- ✅ Training coordinators
- ✅ New employees learning the system

**Time to Read**: 30-40 minutes

**Key Features**:
- Explains each of 6 diagrams in detail
- Shows how to interpret visual elements
- Provides actionable insights from each diagram
- Includes security risk prioritization

---

## 🚀 Quick Start Paths

### Path 1: "I need to see who can access what RIGHT NOW"
1. Open: `file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/AccessControl_Report.html`
2. Tab: "By Folder" → Find your folder → See complete user list
3. Or Tab: "By User" → Search for username → See all accessible folders

**Reference**: [USER_GUIDE.md - Access Control Reports](USER_GUIDE.md#access-control-reports)

---

### Path 2: "I need to understand the permission structure"
1. Open: `file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/index.html`
2. View: 02_GroupHierarchy.html (see 4 permission levels)
3. Then: 06_OverallFlow.html (see complete system)

**Reference**: [GRAPHICS_GUIDE.md - Diagram 2 & 6](GRAPHICS_GUIDE.md#diagram-2-group-hierarchy)

---

### Path 3: "I need to clean up excessive permissions"
1. Read: [ACCESS_CONTROL_GUIDE.md - How to Use for Cleanup](ACCESS_CONTROL_GUIDE.md#how-to-use-for-cleanup)
2. Open: AccessControl_Report.html → "Cleanup Recommendations" tab
3. Follow: 7-step cleanup workflow
4. Export: CSVs for manager approval

**Reference**: [USER_GUIDE.md - Cleanup Workflow](USER_GUIDE.md#cleanup-workflow)

---

### Path 4: "I need to add/remove a user from a group"
1. Edit: `ADConfiguration.json` → Find user → Update "groups" array
2. Regenerate: `.\Generate-AccessControlReport.ps1`
3. Verify: Open AccessControl_Report.html → Check changes
4. Deploy: `.\Configure-ServerAD.ps1`

**Reference**: [USER_GUIDE.md - Common Tasks](USER_GUIDE.md#common-tasks)

---

### Path 5: "I need to create missing AD groups"
1. Check: AccessControl_Report.html → "Cleanup Recommendations" tab
2. Missing: Accounting, HR, Engineering, Buyer (4 groups)
3. Create: Use PowerShell commands in ACCESS_CONTROL_GUIDE.md
4. Update: ADConfiguration.json → Set existsInAD: true

**Reference**: [ACCESS_CONTROL_GUIDE.md - Create Missing Groups](ACCESS_CONTROL_GUIDE.md#step-4-create-missing-groups)

---

### Path 6: "I need to present this to management"
1. Open: 06_OverallFlow.html (big picture)
2. Open: 05_SecurityRisks.html (priority items)
3. Export: AccessControl_UserSummary.csv (per-user summary)
4. Print: Diagrams to PDF (File → Print → Save as PDF)

**Reference**: [GRAPHICS_GUIDE.md - Overall Flow](GRAPHICS_GUIDE.md#diagram-6-overall-flow)

---

## 📋 Common Questions

### Q: Is AccessControl_Report.html based on the current configuration?
**A**: ✅ **YES** - Every entry is generated directly from ADConfiguration.json.  
**Reference**: [ACCESS_CONTROL_GUIDE.md - Data Source Confirmation](ACCESS_CONTROL_GUIDE.md#data-source-confirmation)

---

### Q: How do I refresh reports after making changes?
**A**: Run two PowerShell scripts:
```powershell
cd "ConfigurationFile\Graphic"
.\Generate-AccessControlReport.ps1    # Access control reports
.\Generate-PermissionGraphics.ps1     # Visual diagrams
```
**Time**: 10-15 seconds  
**Reference**: [USER_GUIDE.md - How to Refresh Data](USER_GUIDE.md#how-to-refresh-data)

---

### Q: Who can access the Accounting folder?
**A**: 
- **Web**: AccessControl_Report.html → "By Folder" tab → Find "Accounting"
- **Currently**: 21 users (all AdminIT members)
- **After group creation**: AdminIT + Accounting group members

**Reference**: [USER_GUIDE.md - Interpreting Reports](USER_GUIDE.md#interpreting-the-reports)

---

### Q: What folders can user 'foresta' access?
**A**:
- **Web**: AccessControl_Report.html → "By User" tab → Search "foresta"
- **Currently**: All 9 folders (FullControl via AdminIT + Sellers groups)
- **Note**: RED color coding indicates 7+ folder access

**Reference**: [ACCESS_CONTROL_GUIDE.md - Example Queries](ACCESS_CONTROL_GUIDE.md#example-queries)

---

### Q: Which users are over-permissioned?
**A**:
- **Web**: AccessControl_Report.html → "By User" tab → Look for RED rows
- **Currently**: 21 users with 9-folder access (all AdminIT)
- **Review**: 4 users in AdminIT + Sellers, 8 users in AdminIT + Employee

**Reference**: [ACCESS_CONTROL_GUIDE.md - Identify Over-Permissioned Users](ACCESS_CONTROL_GUIDE.md#step-2-identify-over-permissioned-users)

---

### Q: What are the missing AD groups?
**A**:
- **Accounting** (existsInAD: false)
- **HR** (existsInAD: false)
- **Engineering** (existsInAD: false)
- **Buyer** (existsInAD: false)

**Action**: Create these groups before deploying folder permissions  
**Reference**: [ACCESS_CONTROL_GUIDE.md - Create Missing Groups](ACCESS_CONTROL_GUIDE.md#step-4-create-missing-groups)

---

### Q: How do I export data for manager approval?
**A**:
- **By Folder**: Export AccessControl_FolderSummary.csv
- **By User**: Export AccessControl_UserSummary.csv
- **Complete Data**: Export AccessControl_DetailedReport.csv (294 rows)

**Reference**: [USER_GUIDE.md - Common Tasks](USER_GUIDE.md#task-6-export-reports-for-management-review)

---

### Q: What do the diagram colors mean?
**A**:
- **RED**: 7-9 folders (over-permissioned, review required)
- **YELLOW**: 4-6 folders (moderate access, verify job role)
- **GREEN**: 1-3 folders (appropriate department access)

**Reference**: [USER_GUIDE.md - Understanding Color Codes](USER_GUIDE.md#understanding-color-codes)

---

### Q: How do I troubleshoot "CSV won't open in Excel"?
**A**:
```powershell
# Open explicitly in Excel
Start-Process "excel.exe" -ArgumentList """$PWD\AccessControl_DetailedReport.csv"""

# Or export to .xlsx format
$data = Import-Csv .\AccessControl_DetailedReport.csv
$data | Export-Excel -Path "AccessControl_DetailedReport.xlsx" -AutoSize
```

**Reference**: [USER_GUIDE.md - Troubleshooting](USER_GUIDE.md#issue-2-csv-files-wont-open-in-excel)

---

## 📊 Report Files Quick Reference

### Generated in ConfigurationFile/Graphic/

| File | Purpose | How to Use |
|------|---------|------------|
| **AccessControl_Report.html** | Interactive 4-tab dashboard | Open in browser, explore tabs |
| **AccessControl_DetailedReport.csv** | 294 access entries | Import to Excel for analysis |
| **AccessControl_UserSummary.csv** | 47 users with folder counts | Send to managers for review |
| **AccessControl_FolderSummary.csv** | 9 folders with user lists | Department-specific review |
| **AccessControl_CleanupRecommendations.csv** | Priority action items | Task list for IT team |
| **01_UserGroupAssignments.html** | User-to-group diagram | See group distribution |
| **02_GroupHierarchy.html** | Permission level tree | Understand hierarchy |
| **03_FileServerPermissions.html** | Folder access diagram | Visualize folder permissions |
| **04_ComputerPermissions.html** | Computer object perms | Review AD computer access |
| **05_SecurityRisks.html** | Security priorities | Address critical items |
| **06_OverallFlow.html** | Complete system flow | Big picture overview |
| **index.html** | Diagram navigation | Access all diagrams |

---

## 🔧 Script Quick Reference

### In ConfigurationFile/Graphic/

| Script | Purpose | Usage |
|--------|---------|-------|
| **Generate-AccessControlReport.ps1** | Create access reports | `.\Generate-AccessControlReport.ps1` |
| **Generate-PermissionGraphics.ps1** | Create visual diagrams | `.\Generate-PermissionGraphics.ps1` |

### In Project Root

| Script | Purpose | Usage |
|--------|---------|-------|
| **Configure-ServerAD.ps1** | Deploy to on-premises AD | `.\Configure-ServerAD.ps1 -ConfigFilePath ".\ConfigurationFile\ADConfiguration.json"` |
| **Configure-AzureAD.ps1** | Deploy to Azure AD | `.\Configure-AzureAD.ps1` |
| **Configure-GroupPolicies.ps1** | Create GPOs | `.\Configure-GroupPolicies.ps1` |

---

## 🎯 Documentation Reading Order

### For IT Administrators (First Time Setup)
1. **USER_GUIDE.md** (60 min) - Complete system understanding
2. **ACCESS_CONTROL_GUIDE.md** (40 min) - Access control and cleanup
3. **GRAPHICS_GUIDE.md** (30 min) - Visual diagram interpretation

**Total Time**: ~2-2.5 hours for complete understanding

---

### For Department Managers (Access Review)
1. **USER_GUIDE.md** - Sections:
   - Getting Started (open reports)
   - Access Control Reports - Tab 1 & 2 (folder and user views)
   - Interpreting the Reports (understand color codes)
2. **ACCESS_CONTROL_GUIDE.md** - Section:
   - Example Queries (find specific users/folders)

**Total Time**: ~30-45 minutes

---

### For Security Auditors (Compliance Review)
1. **ACCESS_CONTROL_GUIDE.md** (complete)
2. **GRAPHICS_GUIDE.md** - Diagram 5 (Security Risks)
3. **USER_GUIDE.md** - Troubleshooting section

**Total Time**: ~60-90 minutes

---

### For New IT Staff (Learning the System)
1. **GRAPHICS_GUIDE.md** - Diagram 6 (Overall Flow) - understand big picture
2. **USER_GUIDE.md** - Getting Started + System Architecture
3. **ACCESS_CONTROL_GUIDE.md** - Current Statistics

**Total Time**: ~45 minutes for overview

---

## 📈 Statistics Summary

### Current Environment (as of December 22, 2025)

**Users**: 47 enabled accounts  
**Security Groups**: 11 groups (7 in AD, 4 need creation)  
**Domain Computers**: 84 computer objects  
**Shared Folders**: 9 folders on D:\SharedData  
**Access Entries**: 294 user-folder-permission combinations  

**Distribution**:
- AdminIT: 21 users (FullControl to all folders)
- Sellers: 5 users
- Management: 3 users
- IT: 3 users
- Employee: 14 users
- Machinist: 2 users
- ProductionManagement: 1 user
- Accounting, HR, Engineering, Buyer: 0 users each (groups not created yet)

---

## 🔗 File Locations

### Documentation
```
C:\Users\chevriere\Documents\ADSetupScript\Documentation\
├── INDEX.md                    # This file
├── USER_GUIDE.md               # Complete system guide
├── ACCESS_CONTROL_GUIDE.md     # Access reports guide
└── GRAPHICS_GUIDE.md           # Visual diagrams guide
```

### Configuration
```
C:\Users\chevriere\Documents\ADSetupScript\ConfigurationFile\
├── ADConfiguration.json        # Single source of truth
└── Graphic\                    # Generated reports & diagrams
```

### Web Reports
```
file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/AccessControl_Report.html
file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/index.html
```

---

## 📞 Getting Help

### By Topic

**Access Control Questions** → [ACCESS_CONTROL_GUIDE.md](ACCESS_CONTROL_GUIDE.md)  
**Visual Diagram Questions** → [GRAPHICS_GUIDE.md](GRAPHICS_GUIDE.md)  
**General System Questions** → [USER_GUIDE.md](USER_GUIDE.md)  
**Project Overview** → [../README.md](../README.md)  

### By Role

**IT Admin** → Start with [USER_GUIDE.md](USER_GUIDE.md)  
**Manager** → Start with AccessControl_Report.html  
**Auditor** → Start with [ACCESS_CONTROL_GUIDE.md](ACCESS_CONTROL_GUIDE.md)  
**New Staff** → Start with [GRAPHICS_GUIDE.md - Diagram 6](GRAPHICS_GUIDE.md#diagram-6-overall-flow)  

---

**Last Updated**: December 22, 2025  
**Version**: 1.0  
**Maintained By**: IT Department
