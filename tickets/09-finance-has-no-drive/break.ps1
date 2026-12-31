<#
    Breaks the lab for ticket 09.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-DC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

if (-not (Get-SmbShare | Where-Object { $_.Name -eq 'Finance' })) {
    throw 'This ticket is already active, or scripts\company\02-Create-Shares.ps1 has not run yet.'
}
Remove-SmbShare -Name 'Finance' -Force

Write-Host 'Ticket 09 is ready. Now work on it like a real one: tickets\09-finance-has-no-drive\ticket.md' -ForegroundColor Green
