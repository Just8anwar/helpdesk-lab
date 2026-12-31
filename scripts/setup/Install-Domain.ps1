<#
    The fast way to create the domain on LM-DC01.
    The guide also shows how to do it with the mouse, which teaches you more the first time.
    The virtual machine restarts by itself at the end.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC -Stage BeforeDomain

$lab = Get-LabSetting
$address = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -eq $lab.DcAddress }
if (-not $address) {
    throw "Set the fixed address $($lab.DcAddress) first (step 3 of the domain controller guide)."
}

$recovery = Read-Host 'Choose a recovery password (you only need it to repair the domain)' -AsSecureString
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools | Out-Null
Install-ADDSForest -DomainName $lab.DomainName -DomainNetbiosName $lab.NetBiosName -InstallDns `
    -SafeModeAdministratorPassword $recovery -Force
