# Docker Setup for Windows Containers

## Prerequisites

Docker Desktop must be configured for **Windows containers** (not Linux containers).

## Switch to Windows Containers

### Method 1: Docker Desktop GUI
1. Right-click Docker Desktop icon in system tray
2. Click **"Switch to Windows containers..."**
3. Wait for Docker to restart

### Method 2: PowerShell Command
```powershell
& "C:\Program Files\Docker\Docker\DockerCli.exe" -SwitchWindowsEngine
```

## Verify Windows Containers

```powershell
# Check Docker info
docker info | Select-String "OS/Arch"

# Should show: OS/Arch: windows/amd64
```

## Build Test Environment

### Option 1: Simple Single Container (Recommended)

```powershell
# Navigate to project
cd c:\Users\chevriere\Documents\ADSetupScript

# Build image
docker build -t ad-test-env .

# Run container
docker run -it --name ad-test `
  --platform windows/amd64 `
  -v ${PWD}/ConfigurationFile:C:/Config `
  -v ${PWD}:C:/Scripts `
  ad-test-env
```

### Option 2: Use Pre-built Windows Image

If build fails, use Microsoft's pre-built image directly:

```powershell
# Run without building
docker run -it --name ad-test `
  --platform windows/amd64 `
  -v ${PWD}/ConfigurationFile:C:/Config `
  -v ${PWD}:C:/Scripts `
  mcr.microsoft.com/windows/server:ltsc2022 `
  powershell

# Inside container - copy scripts
cd C:\Scripts
```

### Option 3: Use Docker Compose

```powershell
# Start all containers
docker-compose up -d

# Check status
docker-compose ps

# Access AD server
docker-compose exec ad-server powershell
```

## Troubleshooting

### Error: "no match for platform"

**Solution**: Switch Docker to Windows containers
```powershell
& "C:\Program Files\Docker\Docker\DockerCli.exe" -SwitchWindowsEngine
```

### Error: "image operating system does not match host"

**Solution**: You're in Linux container mode, switch to Windows:
- Right-click Docker Desktop tray icon
- Select "Switch to Windows containers..."

### Error: "Access is denied" or Volume Mount Fails

**Solution**: Enable file sharing in Docker Desktop:
1. Open Docker Desktop
2. Go to Settings → Resources → File Sharing
3. Add `C:\Users\chevriere\Documents\ADSetupScript`
4. Click "Apply & Restart"

### Error: "Insufficient memory"

**Solution**: Increase Docker memory:
1. Open Docker Desktop
2. Go to Settings → Resources
3. Increase Memory to at least 8GB
4. Click "Apply & Restart"

### Error: Image Pull Timeout

**Solution**: Try alternative image:
```powershell
# Use Server Core instead
docker run -it --name ad-test `
  --platform windows/amd64 `
  mcr.microsoft.com/windows/servercore:ltsc2022 `
  powershell
```

## Quick Test Commands

### Inside Container

```powershell
# Verify PowerShell works
$PSVersionTable

# Check scripts are mounted
Get-ChildItem C:\Scripts
Get-ChildItem C:\Config

# Install AD
C:\Scripts\Test-Environment.ps1 -InstallAD

# After restart, run tests
C:\Scripts\Test-Environment.ps1 -FullTest
```

## Alternative: Hyper-V VM (If Docker Fails)

If Windows containers don't work, use Hyper-V:

```powershell
# Create VM
New-VM -Name "AD-Test" `
  -MemoryStartupBytes 4GB `
  -Generation 2 `
  -NewVHDPath "C:\VMs\AD-Test.vhdx" `
  -NewVHDSizeBytes 60GB

# Install Windows Server ISO
# Copy scripts to VM
# Run Configure-ServerAD.ps1 directly
```

## Supported Windows Versions

| Host OS | Docker Support | Windows Containers |
|---------|----------------|-------------------|
| Windows 10 Pro/Enterprise | ✅ Yes | ✅ Yes |
| Windows 11 Pro/Enterprise | ✅ Yes | ✅ Yes |
| Windows Server 2019/2022 | ✅ Yes | ✅ Yes |
| Windows 10 Home | ❌ No | ❌ No |

## Next Steps After Successful Build

1. **Install AD**: `C:\Scripts\Test-Environment.ps1 -InstallAD`
2. **Configure AD**: `C:\Scripts\Configure-ServerAD.ps1`
3. **Run Tests**: `C:\Scripts\Test-Environment.ps1 -FullTest`
4. **Review Results**: Check `C:\Config\TestResults_*.html`

## Clean Up

```powershell
# Stop and remove container
docker stop ad-test
docker rm ad-test

# Remove image
docker rmi ad-test-env

# Clean up volumes
docker volume prune
```
