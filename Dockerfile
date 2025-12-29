# Dockerfile for testing AD configuration scripts
# Note: Requires Docker Desktop with Windows containers enabled
FROM mcr.microsoft.com/windows/server:ltsc2022

# Set working directory
WORKDIR C:/Setup

# Copy scripts and configuration files
COPY ./ConfigurationFile/ C:/Config/
COPY *.ps1 C:/Scripts/

# Set execution policy
RUN powershell -Command "Set-ExecutionPolicy Bypass -Scope LocalMachine -Force"

# Entry point - start PowerShell in interactive mode
ENTRYPOINT ["powershell.exe"]
