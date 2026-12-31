<#
    Checks that the fake company is complete. It only reads and changes nothing.
    Runs on LM-DC01. Use it after the setup, and after a ticket to see if everything is back.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC
Import-Module ActiveDirectory
Import-Module GroupPolicy

$lab = Get-LabSetting
$company = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot 'company.psd1')
$people = @(Import-Csv -Path (Join-Path $PSScriptRoot 'users.csv'))
$script:failed = 0

function Write-Check {
    param([string]$Name, [bool]$Passed)
    if ($Passed) { Write-Host "  OK    $Name" -ForegroundColor Green }
    else {
        Write-Host "  WRONG $Name" -ForegroundColor Red
        $script:failed++
    }
}

$users = @(Get-ADUser -Filter * -SearchBase "OU=Staff,OU=Larkmoor,$($lab.DomainDN)" -Properties LockedOut, Department)
Write-Check -Name "$($people.Count) users exist" -Passed ($users.Count -eq $people.Count)
Write-Check -Name 'no account is locked' -Passed (@($users | Where-Object { $_.LockedOut }).Count -eq 0)

foreach ($department in $company.Departments) {
    $wanted = @(($users | Where-Object { $_.Department -eq $department.Title }).SamAccountName) | Sort-Object
    $real = @((Get-ADGroupMember -Identity "GG-$($department.Name)").SamAccountName) | Sort-Object
    Write-Check -Name "group GG-$($department.Name) matches the department" -Passed (($wanted -join ',') -eq ($real -join ','))
}

$shares = @((Get-SmbShare).Name)
foreach ($name in @('Company') + @($company.Departments | ForEach-Object { $_.Name })) {
    Write-Check -Name "folder $name is shared" -Passed ($shares -contains $name)
}

$policies = @((Get-GPO -All).DisplayName)
foreach ($name in 'LM - Sign-in message', 'LM - Screen lock', 'LM - Finance USB block', 'LM - Remote Desktop for IT') {
    Write-Check -Name "policy '$name' exists" -Passed ($policies -contains $name)
}
$rules = Get-ADDefaultDomainPasswordPolicy -Identity $lab.DomainName
Write-Check -Name 'accounts lock after 5 wrong passwords' -Passed ($rules.LockoutThreshold -eq 5)

foreach ($record in $company.DnsRecords) {
    $answer = Resolve-DnsName -Name "$($record.Name).$($lab.DomainName)" -Type A -Server $lab.DcAddress -DnsOnly -ErrorAction SilentlyContinue
    Write-Check -Name "$($record.Name) has the right address" -Passed (@($answer.IPAddress) -contains $record.Address)
}

if ($script:failed -eq 0) { Write-Host 'Everything is in place.' -ForegroundColor Green }
else { Write-Host "$($script:failed) things are not right." -ForegroundColor Yellow }
