# DUYFIX-DIRECT-LAB: 0.1.0
# LAB-001: read-only VAMT readiness probe.
# No network access, IID/CID collection, key installation, or activation.
# Run in Windows PowerShell 5.1 (x86) on a dedicated test PC.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

function Write-Check {
    param(
        [string]$Name,
        [string]$Result,
        [string]$Detail = ''
    )
    if ($Detail) {
        Write-Host ("[{0}] {1}: {2}" -f $Result, $Name, $Detail)
    } else {
        Write-Host ("[{0}] {1}" -f $Result, $Name)
    }
}

Write-Host ''
Write-Host 'DUYFIX DIRECT LAB | VAMT ENVIRONMENT CHECK' -ForegroundColor Cyan
Write-Host '------------------------------------------'
Write-Check 'Mode' 'READ-ONLY' 'No activation or Microsoft service requests'

if ($env:OS -ne 'Windows_NT') {
    Write-Check 'OS' 'UNSUPPORTED' 'This check is intended for Windows'
    return
}

$isDesktopEdition = ($PSVersionTable.PSEdition -eq 'Desktop')
$isX86 = ([IntPtr]::Size -eq 4)
Write-Check 'PowerShell' 'INFO' ($PSVersionTable.PSVersion.ToString() + ' / ' + [string]$PSVersionTable.PSEdition)
Write-Check 'Process architecture' $(if ($isX86) { 'OK' } else { 'CHECK' }) $(if ($isX86) { 'x86 (32-bit)' } else { '64-bit; VAMT documentation specifies x86 PowerShell' })
if (-not $isDesktopEdition) {
    Write-Check 'PowerShell edition' 'CHECK' 'Use Windows PowerShell rather than pwsh/PowerShell 7'
}

try {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    $admin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Check 'Administrator' $(if ($admin) { 'OK' } else { 'CHECK' }) $(if ($admin) { 'Elevated shell' } else { 'VAMT management may require elevation' })
} catch {
    Write-Check 'Administrator' 'CHECK' 'Unable to inspect current token'
}

$pf86 = [Environment]::GetFolderPath('ProgramFilesX86')
if ([string]::IsNullOrWhiteSpace($pf86)) {
    $pf86 = $env:ProgramFiles
}
$adkRoot = Join-Path -Path $pf86 -ChildPath 'Windows Kits\10\Assessment and Deployment Kit'
$vamtCandidates = @(
    (Join-Path -Path $adkRoot -ChildPath 'VAMT3'),
    (Join-Path -Path $adkRoot -ChildPath 'VAMT')
)
$vamtDirectories = @($vamtCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Container })
if ($vamtDirectories.Count -gt 0) {
    Write-Check 'VAMT folders' 'OK' ($vamtDirectories -join '; ')
} else {
    Write-Check 'VAMT folders' 'CHECK' 'No standard Windows ADK VAMT directory found'
}

# Do not auto-import DLLs or issue any Get-Vamt* commands. The installation
# location may differ and VAMT still needs SQL configuration and permissions.
try {
    $modules = @(Get-Module -ListAvailable -Name VAMT -ErrorAction Stop)
    if ($modules.Count -gt 0) {
        $listed = @($modules | Select-Object -ExpandProperty Version | ForEach-Object { $_.ToString() } | Select-Object -Unique)
        Write-Check 'VAMT PowerShell module' 'OK' ($listed -join ', ')
    } else {
        Write-Check 'VAMT PowerShell module' 'CHECK' 'Not in PSModulePath; ADK may still have VAMT files'
    }
} catch {
    Write-Check 'VAMT PowerShell module' 'CHECK' 'Module discovery failed'
}

try {
    $localSql = @(Get-Service -Name 'MSSQLSERVER','MSSQL$*' -ErrorAction SilentlyContinue)
    if ($localSql.Count -gt 0) {
        Write-Check 'Local SQL service' 'INFO' ('Detected ' + $localSql.Count + ' instance service(s); database configuration not checked')
    } else {
        Write-Check 'Local SQL service' 'INFO' 'Not found; VAMT can also use a remote SQL Server'
    }
} catch {
    Write-Check 'Local SQL service' 'INFO' 'Not checked'
}

Write-Host ''
Write-Host 'NEXT: Install/configure VAMT on the lab PC, then validate cmdlets and'
Write-Host 'eligible license products using Microsoft documentation before any CID test.'
Write-Host '[SAFE] No product keys, IIDs, CIDs, or secrets were collected.'
