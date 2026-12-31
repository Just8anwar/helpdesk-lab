<#
    Breaks the lab for ticket 11.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$game = 'C:\Program Files\Larkmoor Games\Moorhop\Moorhop.exe'
if (-not (Test-Path -LiteralPath $game)) {
    throw 'Moorhop is not installed. Run scripts\company\05-Setup-Client.ps1 first.'
}
$ruleName = 'HomeShield Family - blocked app 0x4D48'
if (-not (Get-NetFirewallRule | Where-Object { $_.DisplayName -eq $ruleName })) {
    New-NetFirewallRule -DisplayName $ruleName -Description 'Blocked by HomeShield Family. Reason: game.' `
        -Direction Outbound -Program $game -Action Block -Profile Any | Out-Null
}

Write-Host 'Ticket 11 is ready. Now work on it like a real one: tickets\11-game-stuck-connecting\ticket.md' -ForegroundColor Green
