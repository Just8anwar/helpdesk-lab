<#
    Breaks the lab for ticket 03.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

Stop-Service -Name Spooler -Force
Set-Service -Name Spooler -StartupType Disabled

Write-Host 'Ticket 03 is ready. Now work on it like a real one: tickets\03-printer-does-nothing\ticket.md' -ForegroundColor Green
