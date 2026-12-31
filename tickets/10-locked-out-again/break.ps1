<#
    Breaks the lab for ticket 10.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$lab = Get-LabSetting
$user = 'carla.nunes'
$folder = 'C:\ProgramData\SupportReports'
$taskName = 'Weekly Support Report'

function Test-Locked {
    $found = ([adsisearcher]"(sAMAccountName=$user)").FindOne()
    if (-not $found) { throw "The user $user was not found." }
    return [long]($found.Properties['lockouttime'] | Select-Object -First 1) -gt 0
}
try { [void](Test-Locked) }
catch { throw 'Cannot read the directory. Sign in as LARKMOOR\Administrator and start LM-DC01.' }

New-Item -ItemType Directory -Path $folder -Force | Out-Null
Set-Content -LiteralPath (Join-Path $folder 'upload.cmd') -Encoding ASCII -Value @(
    '@echo off'
    'rem Uploads the weekly support report. Made by Carla in October.'
    "for /L %%i in (1,1,6) do net use \\$($lab.DcName)\PlayerSupport /user:$($lab.NetBiosName)\$user October-Report-2026 >nul 2>&1"
)

$action = New-ScheduledTaskAction -Execute 'cmd.exe' -Argument "/c `"$folder\upload.cmd`""
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5)
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger `
    -User 'NT AUTHORITY\SYSTEM' -RunLevel Highest -Force | Out-Null
Start-ScheduledTask -TaskName $taskName

Write-Host 'Preparing. This can take up to two minutes.'
$end = (Get-Date).AddMinutes(2)
while (-not (Test-Locked)) {
    if ((Get-Date) -gt $end) {
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
        throw 'The ticket could not be prepared, so it was removed again. Skip it and note the problem.'
    }
    Start-Sleep -Seconds 5
}

Write-Host 'Ticket 10 is ready. Now work on it like a real one: tickets\10-locked-out-again\ticket.md' -ForegroundColor Green
