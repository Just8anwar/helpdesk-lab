<#
    Breaks the lab for ticket 05.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$lab = Get-LabSetting
$address = Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -like "$($lab.NetworkPrefix)*" } | Select-Object -First 1
if (-not $address) { throw 'This PC has no address on the lab network. Start LM-DC01 and restart this VM.' }

Set-DnsClientServerAddress -InterfaceIndex $address.InterfaceIndex -ServerAddresses '8.8.8.8', '8.8.4.4'
Clear-DnsClientCache

Write-Host 'Ticket 05 is ready. Now work on it like a real one: tickets\05-only-google-works\ticket.md' -ForegroundColor Green
