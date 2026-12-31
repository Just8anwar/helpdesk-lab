<#
    Adds DHCP to LM-DC01 and tells its DNS server where to ask about internet names.
    Run it after the domain exists. It is safe to run more than once.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

$lab = Get-LabSetting

Set-DnsServerForwarder -IPAddress '1.1.1.1', '8.8.8.8'
if (-not (Get-DnsServerZone | Where-Object { $_.ZoneName -eq '30.20.10.in-addr.arpa' })) {
    Add-DnsServerPrimaryZone -NetworkId '10.20.30.0/24' -ReplicationScope Domain
}

Install-WindowsFeature -Name DHCP -IncludeManagementTools | Out-Null
Add-DhcpServerSecurityGroup
Restart-Service -Name DHCPServer

$dcFullName = "$($lab.DcName).$($lab.DomainName)"
if (-not (Get-DhcpServerInDC | Where-Object { $_.DnsName -eq $dcFullName })) {
    Add-DhcpServerInDC -DnsName $dcFullName -IPAddress $lab.DcAddress
}
if (-not (Get-DhcpServerv4Scope | Where-Object { $_.ScopeId.IPAddressToString -eq '10.20.30.0' })) {
    Add-DhcpServerv4Scope -Name 'Larkmoor office' -StartRange '10.20.30.100' -EndRange '10.20.30.200' `
        -SubnetMask '255.255.255.0' -State Active
}
Set-DhcpServerv4OptionValue -ScopeId '10.20.30.0' -DnsServer $lab.DcAddress `
    -DnsDomain $lab.DomainName -Router $lab.GatewayAddress

# Tells Server Manager that DHCP is already configured, so it stops showing a warning.
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12' -Name ConfigurationState -Value 2 `
    -ErrorAction SilentlyContinue

Write-Host 'DHCP and DNS are ready. New lab machines now get an address from LM-DC01.' -ForegroundColor Green
