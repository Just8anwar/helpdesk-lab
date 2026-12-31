<#
    Marks a virtual machine as part of the lab and gives it the lab name.
    Run it once inside each Windows virtual machine, never on your real PC.

    Example:  .\Register-LabMachine.ps1 -Role DC
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] [ValidateSet('DC', 'CLIENT')] [string]$Role
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role $Role -Stage Register

$lab = Get-LabSetting
$newName = if ($Role -eq 'DC') { $lab.DcName } else { $lab.ClientName }
$facts = Get-LabFact

Write-Host "This computer: $($facts.ComputerName) ($($facts.Manufacturer) $($facts.Model))"
Write-Host "It will be renamed to $newName and marked as a machine that lab scripts may break."
$answer = Read-Host 'Type THIS IS MY LAB VM to continue'
if ($answer -cne 'THIS IS MY LAB VM') {
    Write-Host 'Nothing was changed.'
    return
}

New-Item -ItemType Directory -Path $lab.LabFolder -Force | Out-Null
[pscustomobject]@{
    Role = $Role
    MachineId = $facts.MachineId
    Created = (Get-Date).ToString('s')
} | ConvertTo-Json | Set-Content -LiteralPath $lab.MarkerPath -Encoding ASCII

if ($facts.ComputerName -eq $newName) {
    Write-Host "Done. The name is already $newName." -ForegroundColor Green
}
else {
    Rename-Computer -NewName $newName -Force
    Write-Host "Done. Restart this virtual machine now so the name $newName takes effect." -ForegroundColor Green
}
