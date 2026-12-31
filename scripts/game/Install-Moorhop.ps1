<#
    Builds the practice game from the source code in this folder and installs it on LM-PC01.
    It uses the C# compiler that is part of Windows, so nothing is downloaded.
    Run it again to reinstall the game.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role CLIENT

$compiler = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$gameFolder = 'C:\Program Files\Larkmoor Games\Moorhop'
$settingsFolder = 'C:\ProgramData\Larkmoor Games\Moorhop'
$game = Join-Path $gameFolder 'Moorhop.exe'
$guard = Join-Path $gameFolder 'MoorGuard.exe'

if (Get-Service -Name MoorGuard -ErrorAction SilentlyContinue) {
    Stop-Service -Name MoorGuard -Force
}
Get-Process -Name Moorhop -ErrorAction SilentlyContinue | Stop-Process -Force
New-Item -ItemType Directory -Path $gameFolder, $settingsFolder -Force | Out-Null

function Invoke-Compiler {
    param([string]$Source, [string]$Output, [string]$Target)
    & $compiler /nologo "/target:$Target" "/out:$Output" /reference:System.ServiceProcess.dll `
        /reference:System.Windows.Forms.dll /reference:System.Drawing.dll (Join-Path $PSScriptRoot $Source)
    if ($LASTEXITCODE -ne 0) { throw "Could not build $Source." }
}
Invoke-Compiler -Source 'Moorhop.cs' -Output $game -Target 'winexe'
Invoke-Compiler -Source 'MoorGuard.cs' -Output $guard -Target 'exe'

# A reinstall keeps the settings of the player, like most real games do.
$settings = Join-Path $settingsFolder 'settings.ini'
if (-not (Test-Path -LiteralPath $settings)) {
    Set-Content -LiteralPath $settings -Encoding ASCII -Value 'Width=960', 'Height=540', 'Fullscreen=0'
}
# Players must be able to change their settings.
& icacls.exe $settingsFolder /grant '*S-1-5-32-545:(OI)(CI)M' | Out-Null

if (-not (Get-Service -Name MoorGuard -ErrorAction SilentlyContinue)) {
    New-Service -Name MoorGuard -BinaryPathName "`"$guard`"" -DisplayName 'MoorGuard anti-cheat' `
        -Description 'Practice dummy for the helpdesk lab. It does nothing.' -StartupType Automatic | Out-Null
}
Set-Service -Name MoorGuard -StartupType Automatic
Start-Service -Name MoorGuard

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut('C:\Users\Public\Desktop\Moorhop.lnk')
$shortcut.TargetPath = $game
$shortcut.WorkingDirectory = $gameFolder
$shortcut.Save()

Write-Host '  Moorhop is installed. There is a shortcut on the desktop.' -ForegroundColor Green
