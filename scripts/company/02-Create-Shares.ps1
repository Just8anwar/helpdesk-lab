<#
    Creates the shared folders on LM-DC01 and decides who can open them.
    Runs on LM-DC01, after 01-Create-Directory.ps1. Safe to run again.

    Two locks protect a shared folder, and a user must pass both:
      - share permissions: checked when you come in over the network
      - NTFS permissions:  checked on the folder itself
    Here the share lets every signed-in user in, and NTFS decides who really gets access.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC

$lab = Get-LabSetting
$company = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot 'company.psd1')
$rootFolder = 'C:\Shares'

# Windows translates these group names, so look them up by their fixed ID.
function Get-NameFromSid {
    param([string]$Sid)
    return (New-Object Security.Principal.SecurityIdentifier($Sid)).Translate([Security.Principal.NTAccount]).Value
}
$administrators = Get-NameFromSid -Sid 'S-1-5-32-544'
$signedInUsers = Get-NameFromSid -Sid 'S-1-5-11'

function Set-FolderAccess {
    param([string]$Path, [string[]]$Rules)
    # SYSTEM and Administrators always keep full control.
    $arguments = @($Path, '/inheritance:r', '/grant:r', '*S-1-5-18:(OI)(CI)F', '*S-1-5-32-544:(OI)(CI)F') + $Rules
    & icacls.exe $arguments | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "icacls could not set the permissions on $Path." }
}

function Add-MissingShare {
    param([string]$Name, [string]$Description, [string[]]$Rules, [string]$Note)
    $path = Join-Path $rootFolder $Name
    New-Item -ItemType Directory -Path $path -Force | Out-Null
    Set-FolderAccess -Path $path -Rules $Rules
    $readme = Join-Path $path 'READ ME.txt'
    if (-not (Test-Path -LiteralPath $readme)) { Set-Content -LiteralPath $readme -Value $Note -Encoding ASCII }
    if (-not (Get-SmbShare | Where-Object { $_.Name -eq $Name })) {
        New-SmbShare -Name $Name -Path $path -Description $Description -FullAccess $administrators `
            -ChangeAccess $signedInUsers -FolderEnumerationMode AccessBased | Out-Null
        Write-Host "  added \\$($lab.DcName)\$Name"
    }
}

Write-Host 'Shared folders'
Add-MissingShare -Name 'Company' -Description 'Everyone can read, HR can change' `
    -Rules "$($lab.NetBiosName)\GG-AllStaff:(OI)(CI)RX", "$($lab.NetBiosName)\GG-HR:(OI)(CI)M" `
    -Note 'Company news and forms. Everyone can read this folder. HR keeps it up to date.'
foreach ($department in $company.Departments) {
    Add-MissingShare -Name $department.Name -Description "Files of $($department.Title)" `
        -Rules "$($lab.NetBiosName)\GG-$($department.Name):(OI)(CI)M" `
        -Note "Files of the $($department.Title) department. Only this department can open the folder."
}

# A few fake files, so the folders look used.
$samples = @{
    'Company\Holiday calendar.txt' = 'The office is closed on 1 January, 1 May and 25 December.'
    'Company\How to ask for time off.txt' = 'Fill in the form and send it to Amina in HR.'
    'Finance\Payroll January.csv' = "EmployeeId,Hours`r`nLM1003,160`r`nLM1010,152`r`nLM1016,160"
    'Marketing\Moorhop launch plan.txt' = 'Trailer first, then the demo, then the launch stream.'
    'PlayerSupport\Reply examples.txt' = 'Always thank the player for the details they sent.'
    'Development\Build notes 1.4.2.txt' = 'Fixed: frog falls through the floor on level 3.'
}
foreach ($name in $samples.Keys) {
    $file = Join-Path $rootFolder $name
    if (-not (Test-Path -LiteralPath $file)) { Set-Content -LiteralPath $file -Value $samples[$name] -Encoding ASCII }
}

Write-Host 'Done. Test it by signing in to LM-PC01 as a normal user.' -ForegroundColor Green
