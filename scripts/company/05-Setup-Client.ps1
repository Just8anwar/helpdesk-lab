<#
    Prepares LM-PC01 for its fake users: helpdesk admin rights, a printer and a small game.
    Runs on LM-PC01, after the scripts on LM-DC01 and lm-srv01. Safe to run again.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$lab = Get-LabSetting

Write-Host 'Helpdesk staff become administrators of this PC'
$helpdesk = "$($lab.NetBiosName)\GG-IT-Helpdesk"
try {
    Add-LocalGroupMember -SID 'S-1-5-32-544' -Member $helpdesk
}
catch {
    # Being a member already is fine. Anything else is a real problem.
    if ($_.FullyQualifiedErrorId -notlike 'MemberExists*') { throw }
}

Write-Host 'Front desk printer'
$port = 'FRONTDESK'
$printer = 'Front Desk Printer'
if (-not (Get-PrinterPort | Where-Object { $_.Name -eq $port })) {
    Add-PrinterPort -Name $port -PrinterHostAddress $lab.LinuxAddress
}
if (-not (Get-PrinterDriver | Where-Object { $_.Name -eq 'Generic / Text Only' })) {
    Add-PrinterDriver -Name 'Generic / Text Only'
}
if (-not (Get-Printer | Where-Object { $_.Name -eq $printer })) {
    Add-Printer -Name $printer -DriverName 'Generic / Text Only' -PortName $port -Location 'Reception'
}

Write-Host 'Moorhop, the company game'
& (Join-Path $PSScriptRoot '..\game\Install-Moorhop.ps1')

& gpupdate.exe /force | Out-Null
Write-Host 'Done. Restart this virtual machine.' -ForegroundColor Green
