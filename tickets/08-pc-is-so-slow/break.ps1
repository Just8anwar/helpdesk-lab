<#
    Breaks the lab for ticket 08.
    SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
    Runs on LM-PC01.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\..\scripts\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$folder = 'C:\ProgramData\ColorPick'
$taskName = 'ColorPick Updater'
New-Item -ItemType Directory -Path $folder -Force | Out-Null

# This only keeps the processor busy. It stops by itself after 3 hours.
Set-Content -LiteralPath (Join-Path $folder 'updater.ps1') -Encoding ASCII -Value @'
$end = (Get-Date).AddHours(3)
$workers = foreach ($number in 1..[Environment]::ProcessorCount) {
    $worker = [PowerShell]::Create()
    [void]$worker.AddScript({ param($End) while ((Get-Date) -lt $End) { [void][Math]::Sqrt(12345) } }).AddArgument($end)
    [void]$worker.BeginInvoke()
    $worker
}
while ((Get-Date) -lt $end) { Start-Sleep -Seconds 30 }
$workers | ForEach-Object { $_.Dispose() }
'@

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$folder\updater.ps1`""
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger (New-ScheduledTaskTrigger -AtLogOn) `
    -User 'NT AUTHORITY\SYSTEM' -RunLevel Highest -Force | Out-Null
Start-ScheduledTask -TaskName $taskName

Write-Host 'Ticket 08 is ready. Now work on it like a real one: tickets\08-pc-is-so-slow\ticket.md' -ForegroundColor Green
