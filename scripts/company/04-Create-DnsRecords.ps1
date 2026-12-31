<#
    Gives the Linux server and its services names, such as tickets.corp.larkmoor.test.
    Runs on LM-DC01. Safe to run again: it puts every record back to the right address.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

$lab = Get-LabSetting
$company = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot 'company.psd1')

foreach ($record in $company.DnsRecords) {
    $old = Get-DnsServerResourceRecord -ZoneName $lab.DomainName -RRType A |
        Where-Object { $_.HostName -eq $record.Name }
    if ($old) { $old | Remove-DnsServerResourceRecord -ZoneName $lab.DomainName -Force }
    Add-DnsServerResourceRecordA -ZoneName $lab.DomainName -Name $record.Name -IPv4Address $record.Address
    Write-Host "  $($record.Name).$($lab.DomainName) -> $($record.Address)"
}
Clear-DnsServerCache -Force
Write-Host 'Done.' -ForegroundColor Green
