<#
.SYNOPSIS
  Installs Sysmon on the lab Windows VM with endpoint\sysmon-lab.xml.
.DESCRIPTION
  Downloads Sysmon from the official Sysinternals URL, checks the Authenticode
  signature, installs the 64-bit driver and applies the lab config.
  Run in an elevated PowerShell on the Windows 11 evaluation VM only.
.PARAMETER ConfigPath
  Path to the Sysmon config. Defaults to sysmon-lab.xml next to this script.
.PARAMETER Uninstall
  Removes Sysmon instead of installing it.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'sysmon-lab.xml'),
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script from an elevated PowerShell window.'
}

$workDir = Join-Path $env:ProgramData 'eaql\sysmon'
New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$sysmonExe = Join-Path $workDir 'Sysmon64.exe'

if ($Uninstall) {
    if (Test-Path $sysmonExe) {
        & $sysmonExe -u force
        Write-Host 'Sysmon removed.'
    } else {
        Write-Host 'Sysmon64.exe not found in the lab folder. Nothing to remove.'
    }
    return
}

if (-not (Test-Path $ConfigPath)) {
    throw "Config not found: $ConfigPath"
}

$zipPath = Join-Path $workDir 'Sysmon.zip'
Write-Host 'Downloading Sysmon from download.sysinternals.com ...'
Invoke-WebRequest -Uri 'https://download.sysinternals.com/files/Sysmon.zip' -OutFile $zipPath -UseBasicParsing
Expand-Archive -Path $zipPath -DestinationPath $workDir -Force

$sig = Get-AuthenticodeSignature -FilePath $sysmonExe
if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
    throw "Sysmon64.exe signature check failed: $($sig.Status)"
}

$service = Get-Service -Name 'Sysmon64' -ErrorAction SilentlyContinue
if ($service) {
    Write-Host 'Sysmon already installed. Updating config.'
    & $sysmonExe -c $ConfigPath
} else {
    & $sysmonExe -accepteula -i $ConfigPath
}

Get-Service -Name 'Sysmon64' | Format-Table Name, Status
Write-Host 'Check events in Event Viewer: Applications and Services Logs > Microsoft > Windows > Sysmon > Operational'
