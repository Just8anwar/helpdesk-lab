<#
    Sets the company rules: passwords, account lockout, network drives and PC settings.
    Runs on LM-DC01, after 02-Create-Shares.ps1. Safe to run again.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC
Import-Module ActiveDirectory
Import-Module GroupPolicy

$lab = Get-LabSetting
$company = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot 'company.psd1')
$root = "OU=Larkmoor,$($lab.DomainDN)"

Write-Host 'Password and lockout rules'
Set-ADDefaultDomainPasswordPolicy -Identity $lab.DomainName `
    -MinPasswordLength 12 -ComplexityEnabled $true -PasswordHistoryCount 10 `
    -MaxPasswordAge (New-TimeSpan -Days 365) -MinPasswordAge (New-TimeSpan -Days 0) `
    -LockoutThreshold 5 -LockoutDuration (New-TimeSpan -Minutes 30) `
    -LockoutObservationWindow (New-TimeSpan -Minutes 30)

Write-Host 'Sign-in scripts that connect the network drives'
$netlogon = "C:\Windows\SYSVOL\sysvol\$($lab.DomainName)\scripts"
foreach ($department in $company.Departments) {
    $lines = @(
        '@echo off'
        'rem Larkmoor Games: connects drive P: (Company) and drive S: (your department).'
        'net use P: /delete /y >nul 2>&1'
        'net use S: /delete /y >nul 2>&1'
        "net use P: \\$($lab.DcName)\Company /persistent:no"
        "net use S: \\$($lab.DcName)\$($department.Name) /persistent:no"
    )
    Set-Content -LiteralPath (Join-Path $netlogon "logon-$($department.Name).cmd") -Value $lines -Encoding ASCII
}

function Add-MissingPolicy {
    param([string]$Name, [string]$Comment, [string]$Target, [hashtable[]]$Settings)
    if (-not (Get-GPO -All | Where-Object { $_.DisplayName -eq $Name })) {
        New-GPO -Name $Name -Comment $Comment | Out-Null
        Write-Host "  added policy '$Name'"
    }
    foreach ($setting in $Settings) {
        Set-GPRegistryValue -Name $Name -Key $setting.Key -ValueName $setting.ValueName `
            -Type $setting.Type -Value $setting.Value | Out-Null
    }
    if (-not ((Get-GPInheritance -Target $Target).GpoLinks | Where-Object { $_.DisplayName -eq $Name })) {
        New-GPLink -Name $Name -Target $Target -LinkEnabled Yes | Out-Null
    }
}

Write-Host 'Group policies'
$system = 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System'
Add-MissingPolicy -Name 'LM - Sign-in message' -Comment 'Shows a notice before sign-in' `
    -Target "OU=Workstations,$root" -Settings @(
    @{ Key = $system; ValueName = 'legalnoticecaption'; Type = 'String'; Value = 'Larkmoor Games' }
    @{ Key = $system; ValueName = 'legalnoticetext'; Type = 'String'; Value = 'This PC is for work at Larkmoor Games. Call the helpdesk on 230 if you need help.' }
)
Add-MissingPolicy -Name 'LM - Screen lock' -Comment 'Locks the screen after 15 minutes without use' `
    -Target "OU=Workstations,$root" -Settings @(
    @{ Key = $system; ValueName = 'InactivityTimeoutSecs'; Type = 'DWord'; Value = 900 }
)
Add-MissingPolicy -Name 'LM - Finance USB block' -Comment 'Finance staff cannot use USB sticks' `
    -Target "OU=Finance,OU=Staff,$root" -Settings @(
    @{ Key = 'HKCU\Software\Policies\Microsoft\Windows\RemovableStorageDevices'; ValueName = 'Deny_All'; Type = 'DWord'; Value = 1 }
)

$remote = 'LM - Remote Desktop for IT'
Add-MissingPolicy -Name $remote -Comment 'Lets the helpdesk connect to office PCs' `
    -Target "OU=Workstations,$root" -Settings @(
    @{ Key = 'HKLM\Software\Policies\Microsoft\Windows NT\Terminal Services'; ValueName = 'fDenyTSConnections'; Type = 'DWord'; Value = 0 }
)
$store = "$($lab.DomainName)\$remote"
if (-not (Get-NetFirewallRule -PolicyStore $store -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -PolicyStore $store -DisplayName 'Remote Desktop from the office network' `
        -Direction Inbound -Protocol TCP -LocalPort 3389 -RemoteAddress '10.20.30.0/24' -Action Allow | Out-Null
}

Write-Host 'Done. Run "gpupdate /force" on LM-PC01, then restart it.' -ForegroundColor Green
