<#
    Breaks the lab for ticket 12.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-DC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

$lab = Get-LabSetting
$name = 'tickets'
$records = Get-DnsServerResourceRecord -ZoneName $lab.DomainName -RRType A | Where-Object { $_.HostName -eq $name }
if ($records) { $records | Remove-DnsServerResourceRecord -ZoneName $lab.DomainName -Force }
Add-DnsServerResourceRecordA -ZoneName $lab.DomainName -Name $name -IPv4Address '10.20.30.21'
Clear-DnsServerCache -Force

Write-Host 'Ticket 12 is ready. Now work on it like a real one: tickets\12-ticket-page-wont-open\ticket.md' -ForegroundColor Green
