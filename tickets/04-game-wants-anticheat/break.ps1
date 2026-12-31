<#
    Breaks the lab for ticket 04.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

Stop-Service -Name MoorGuard -Force
Set-Service -Name MoorGuard -StartupType Disabled
Set-Content -LiteralPath 'C:\Users\Public\Documents\UltraBoost-log.txt' -Encoding ASCII -Value @(
    'UltraBoost 3000 - GAMING MODE ON'
    'Cleaned temporary files ......... done'
    'Turned off useless service ...... MoorGuard'
    'Your PC is now 300% faster!'
)

Write-Host 'Ticket 04 is ready. Now work on it like a real one: tickets\04-game-wants-anticheat\ticket.md' -ForegroundColor Green
