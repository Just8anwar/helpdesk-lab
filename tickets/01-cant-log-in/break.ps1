<#
    Breaks the lab for ticket 01.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-DC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

Import-Module ActiveDirectory
Add-Type -AssemblyName System.DirectoryServices.AccountManagement

$lab = Get-LabSetting
$user = 'grace.mbeki'
$domain = New-Object DirectoryServices.AccountManagement.PrincipalContext('Domain', $lab.DomainName)

$locked = $false
for ($try = 1; $try -le 10 -and -not $locked; $try++) {
    [void]$domain.ValidateCredentials($user, "wrong-password-$try-$(Get-Random)")
    $locked = (Get-ADUser -Identity $user -Properties LockedOut).LockedOut
}
if (-not $locked) {
    throw 'The account did not lock. Run scripts\company\03-Create-Policies.ps1 and try again.'
}

Write-Host 'Ticket 01 is ready. Now work on it like a real one: tickets\01-cant-log-in\ticket.md' -ForegroundColor Green
