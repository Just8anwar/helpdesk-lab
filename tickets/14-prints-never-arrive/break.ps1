<#
    Breaks the lab for ticket 14.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$printer = 'Front Desk Printer'
$wrongPort = 'RECEPTION-NEW'
if (-not (Get-Printer | Where-Object { $_.Name -eq $printer })) {
    throw 'The printer is not installed. Run scripts\company\05-Setup-Client.ps1 first.'
}
if (-not (Get-PrinterPort | Where-Object { $_.Name -eq $wrongPort })) {
    Add-PrinterPort -Name $wrongPort -PrinterHostAddress '10.20.30.99'
}
Set-Printer -Name $printer -PortName $wrongPort

Write-Host 'Ticket 14 is ready. Now work on it like a real one: tickets\14-prints-never-arrive\ticket.md' -ForegroundColor Green
