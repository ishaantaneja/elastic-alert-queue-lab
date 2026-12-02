<#
.SYNOPSIS
  Enrols Elastic Agent 8.19.26 on the lab Windows VM into the Fleet policy that
  carries Elastic Defend and the Windows integration.
.DESCRIPTION
  Downloads the Windows agent zip from artifacts.elastic.co, verifies its
  SHA-512 against the published checksum, and runs "elastic-agent install".
  The enrollment token is passed on the command line and is never written to disk
  by this script. Copy it from Kibana > Fleet > Enrollment tokens.

  --insecure is used because the lab Fleet Server uses a self-signed certificate.
  Use it only on the isolated host-only network described in RUN.md.
.PARAMETER FleetUrl
  Fleet Server URL as seen from the VM, for example https://192.168.56.1:8220
.PARAMETER EnrollmentToken
  Enrollment token for the "Lab Windows Endpoint" policy.
.PARAMETER Uninstall
  Removes Elastic Agent instead of installing it.
.EXAMPLE
  .\Install-ElasticAgent.ps1 -FleetUrl https://192.168.56.1:8220 -EnrollmentToken <token>
#>
[CmdletBinding(DefaultParameterSetName = 'Install')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'Install')]
    [ValidatePattern('^https://')]
    [string]$FleetUrl,

    [Parameter(Mandatory = $true, ParameterSetName = 'Install')]
    [string]$EnrollmentToken,

    [Parameter(ParameterSetName = 'Uninstall')]
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$Version = '8.19.26'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script from an elevated PowerShell window.'
}

if ($Uninstall) {
    $installed = 'C:\Program Files\Elastic\Agent\elastic-agent.exe'
    if (Test-Path $installed) {
        & $installed uninstall --force
    } else {
        Write-Host 'Elastic Agent is not installed.'
    }
    return
}

$name = "elastic-agent-$Version-windows-x86_64"
$base = 'https://artifacts.elastic.co/downloads/beats/elastic-agent'
$workDir = Join-Path $env:ProgramData 'eaql\agent'
New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$zipPath = Join-Path $workDir "$name.zip"

Write-Host "Downloading $name.zip ..."
Invoke-WebRequest -Uri "$base/$name.zip" -OutFile $zipPath -UseBasicParsing
$expected = ((Invoke-WebRequest -Uri "$base/$name.zip.sha512" -UseBasicParsing).Content -split '\s+')[0].ToLower()
$actual = (Get-FileHash -Path $zipPath -Algorithm SHA512).Hash.ToLower()
if ($expected -ne $actual) {
    throw "SHA-512 mismatch for $name.zip"
}
Write-Host 'SHA-512 verified.'

Expand-Archive -Path $zipPath -DestinationPath $workDir -Force
Push-Location (Join-Path $workDir $name)
try {
    .\elastic-agent.exe install `
        --url=$FleetUrl `
        --enrollment-token=$EnrollmentToken `
        --insecure `
        --non-interactive
} finally {
    Pop-Location
}

Get-Service -Name 'Elastic Agent' | Format-Table Name, Status
Write-Host 'Check Kibana > Fleet > Agents. The agent should show Healthy within a few minutes.'
