<#
    Breaks the lab for ticket 06.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$settings = 'C:\ProgramData\Larkmoor Games\Moorhop\settings.ini'
if (-not (Test-Path -LiteralPath $settings)) {
    throw 'Moorhop is not installed. Run scripts\company\05-Setup-Client.ps1 first.'
}
Get-Process -Name Moorhop -ErrorAction SilentlyContinue | Stop-Process -Force
Set-Content -LiteralPath $settings -Encoding ASCII -Value 'Width=99999', 'Height=0', 'Fullscreen=1'

Write-Host 'Ticket 06 is ready. Now work on it like a real one: tickets\06-game-closes-itself\ticket.md' -ForegroundColor Green
