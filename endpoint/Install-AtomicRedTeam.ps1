<#
.SYNOPSIS
  Installs Invoke-AtomicRedTeam and the atomics folder (YAML only, no payloads)
  on the lab Windows VM, plus the AtomicTestHarnesses module used by T1059.001 test 15.
.DESCRIPTION
  Uses the official installer from github.com/redcanaryco/invoke-atomicredteam.
  The installer is saved to disk first so you can read it before it runs.
  Run on the isolated Windows 11 evaluation VM only, never on a work or personal machine.
.PARAMETER InstallPath
  Where Atomic Red Team is installed. Default C:\AtomicRedTeam.
#>
[CmdletBinding()]
param(
    [string]$InstallPath = 'C:\AtomicRedTeam'
)

$ErrorActionPreference = 'Stop'

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$workDir = Join-Path $env:ProgramData 'eaql\atomic'
New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$installer = Join-Path $workDir 'install-atomicredteam.ps1'

Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/redcanaryco/invoke-atomicredteam/master/install-atomicredteam.ps1' -OutFile $installer -UseBasicParsing
Write-Host "Installer saved to $installer. Review it if you want, then press Enter to continue."
[void](Read-Host)

. $installer
Install-AtomicRedTeam -InstallPath $InstallPath -getAtomics -NoPayloads -Force

if (-not (Get-Module -ListAvailable -Name AtomicTestHarnesses)) {
    Install-Module -Name AtomicTestHarnesses -Scope CurrentUser -Force
}

$profileLine = "Import-Module '$InstallPath\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1' -Force"
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
if (-not (Select-String -Path $PROFILE -SimpleMatch $profileLine -Quiet)) {
    Add-Content -Path $PROFILE -Value $profileLine
}
$PSDefaultParameterValues['Invoke-AtomicTest:PathToAtomicsFolder'] = "$InstallPath\atomics"

Import-Module "$InstallPath\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1" -Force
Write-Host 'Installed. Try: Invoke-AtomicTest T1087.001 -TestNumbers 8 -ShowDetailsBrief'
