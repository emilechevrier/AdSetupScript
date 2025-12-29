# DEPRECATED - Duplicate Permission Analysis Files

**Date**: December 22, 2025  
**Status**: ⚠️ **DEPRECATED** - Data consolidated into ADConfiguration.json

---

## Important Notice

These CSV files and analysis reports have been **consolidated into ADConfiguration.json** as part of the single source of truth initiative.

### New Location

All duplicate permission information and cleanup recommendations are now in:
```
ConfigurationFile/ADConfiguration.json
```

**Section**: `permissionTemplates.cleanupRecommendations`  
**Section**: `permissionTemplates.duplicatePermissionSummary`

---

## What Was Moved

### From These Files → To ADConfiguration.json

1. **AllDuplicatePermissions.csv** (2,688 entries)
   - → `duplicatePermissionSummary.totalDuplicateEntries`
   - → Individual items in `cleanupRecommendations[]`

2. **DuplicatesByIdentity.csv** (Summary by identity)
   - → `duplicatePermissionSummary.topDuplicateIdentities[]`
   - → Quantified data in each recommendation

3. **DuplicatePermissionsSummary.csv** (Per-computer summary)
   - → `duplicatePermissionSummary.totalComputersAffected`
   - → Per-recommendation `affectedSystems` counts

4. **DetailedDuplicatesWithPriority.csv** (Prioritized list)
   - → `cleanupRecommendations[].priority` (CRITICAL/HIGH/MEDIUM)
   - → `cleanupRecommendations[].scriptAction` (PowerShell commands)

5. **directoryAccess.md** (Analysis document)
   - → `cleanupRecommendations[].recommendation` (detailed guidance)
   - → New documentation in `Documentation/ACCESS_CONTROL_GUIDE.md`

---

## Why Consolidation?

### Problems with Scattered Data
- ❌ Multiple sources of truth
- ❌ Data synchronization issues
- ❌ Difficult to track what's been fixed
- ❌ Reports can become stale
- ❌ No version control integration

### Benefits of ADConfiguration.json
- ✅ Single source of truth
- ✅ Version controlled with configuration
- ✅ Programmatically accessible
- ✅ Always current with configuration state
- ✅ Scripts can reference directly
- ✅ Documentation references one location

---

## New Access Methods

### View Cleanup Recommendations

**Option 1: JSON Viewer**
```powershell
$config = Get-Content "..\ADConfiguration.json" -Raw | ConvertFrom-Json
$config.permissionTemplates.cleanupRecommendations | Format-Table -AutoSize
```

**Option 2: Interactive Dashboard**
```
file:///C:/Users/chevriere/Documents/ADSetupScript/ConfigurationFile/Graphic/AccessControl_Report.html
```
Navigate to: **Cleanup Recommendations** tab

**Option 3: Documentation**
```
Documentation/ACCESS_CONTROL_GUIDE.md
Documentation/USER_GUIDE.md (Section: Security Risks)
```

### View Duplicate Statistics

```powershell
$config = Get-Content "..\ADConfiguration.json" -Raw | ConvertFrom-Json
$config.permissionTemplates.duplicatePermissionSummary
```

**Output**:
- Total computers affected: 84
- Total duplicate types: 756
- Total duplicate entries: 2,688
- Duplicate percentage: 60.3%
- Top duplicate identities with counts

---

## Migration Details

### Data Accuracy
- All numerical data preserved (entry counts, affected systems)
- All identities and groups documented
- Priority levels maintained (CRITICAL → HIGH → MEDIUM)
- PowerShell scripts included for remediation

### Enhanced Information
The consolidated data now includes:
- ✅ **scriptAction**: Ready-to-run PowerShell commands
- ✅ **verificationQuery**: Commands to verify fixes
- ✅ **affectedUsers**: Specific usernames for individual permissions
- ✅ **affectedGroups**: Groups that need creation
- ✅ **affectedFolders**: Folders impacted by missing groups

---

## Cleanup Priority Order

As documented in ADConfiguration.json cleanupRecommendations:

1. **CRITICAL** - Everyone ExtendedRight (84 computers)
2. **HIGH** - Pre-Windows 2000 Access (1,092 duplicates)
3. **HIGH** - Domain Admins duplicates (546 entries)
4. **HIGH** - Exchange permissions (504 entries - if unused)
5. **HIGH** - Missing AD groups (4 groups, sensitive folders)
6. **HIGH** - AdminIT over-permission (28 users, 14 dual memberships)
7. **MEDIUM** - Individual user permissions (5 users, 42 entries)
8. **MEDIUM** - SBS Folder Operators (168 entries)
9. **MEDIUM** - Domain Power Users (168 entries)
10. **MEDIUM** - System duplicates (NT AUTHORITY entries)

---

## File Status

### Keep for Historical Reference Only
These files remain for historical audit purposes but should **NOT** be used as active references:

- ✅ Keep: AllDuplicatePermissions.csv (raw audit data)
- ✅ Keep: DuplicatesByIdentity.csv (baseline comparison)
- ✅ Keep: DuplicatePermissionsSummary.csv (original scan)
- ✅ Keep: DetailedDuplicatesWithPriority.csv (original analysis)
- ✅ Keep: directoryAccess.md (original report)

### Archive Recommendation
```powershell
# Create archive for historical reference
$archiveDate = Get-Date -Format "yyyy-MM-dd"
$archivePath = ".\Archive_$archiveDate"
New-Item -ItemType Directory -Path $archivePath

# CSV files have been moved to AuditFolder (where all audit data belongs)
# Move directoryAccess.md to archive if desired
Move-Item "directoryAccess.md" $archivePath -ErrorAction SilentlyContinue
```

**Note**: All CSV files have been **moved to AuditFolder/** where audit data belongs:
- ✅ `AllDuplicatePermissions.csv` → **AuditFolder/**
- ✅ `DuplicatesByIdentity.csv` → **AuditFolder/**
- ✅ `DuplicatePermissionsSummary.csv` → **AuditFolder/**
- ✅ `DetailedDuplicatesWithPriority.csv` → **AuditFolder/**

Only `directoryAccess.md` remains in this folder for historical reference.

---

## Regeneration

If you need fresh duplicate analysis:

1. **Run AD audit** (if you have audit scripts)
2. **Update ADConfiguration.json** cleanupRecommendations section
3. **Regenerate visualizations**:
   ```powershell
   cd "..\Graphic"
   .\Generate-AccessControlReport.ps1
   .\Generate-PermissionGraphics.ps1
   ```

---

## Questions?

**For cleanup guidance**: See `Documentation/ACCESS_CONTROL_GUIDE.md`  
**For current statistics**: Open `ADConfiguration.json` → `duplicatePermissionSummary`  
**For action items**: Open `ADConfiguration.json` → `cleanupRecommendations`  
**For visual reports**: Open `Graphic/05_SecurityRisks.html`

---

**Last Updated**: December 22, 2025  
**Consolidated By**: IT Department  
**Reason**: Single source of truth initiative
