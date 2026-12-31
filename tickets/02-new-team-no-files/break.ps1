<#
    Breaks the lab for ticket 02.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-DC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

Import-Module ActiveDirectory

$user = 'ethan.brooks'
$oldGroup = 'GG-PlayerSupport'
$newGroup = 'GG-Marketing'

if ((Get-ADGroupMember -Identity $oldGroup).SamAccountName -notcontains $user) {
    Add-ADGroupMember -Identity $oldGroup -Members $user
}
if ((Get-ADGroupMember -Identity $newGroup).SamAccountName -contains $user) {
    Remove-ADGroupMember -Identity $newGroup -Members $user -Confirm:$false
}
Set-ADUser -Identity $user -Department 'Marketing' -Title 'Community Assistant' `
    -Manager 'sofia.marino' -ScriptPath 'logon-Marketing.cmd'

Write-Host 'Ticket 02 is ready. Now work on it like a real one: tickets\02-new-team-no-files\ticket.md' -ForegroundColor Green
