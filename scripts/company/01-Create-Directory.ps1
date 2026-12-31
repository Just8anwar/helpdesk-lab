<#
    Creates the company in Active Directory: folders (OUs), groups and 30 users.
    Runs on LM-DC01. Safe to run again: it only adds what is missing.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\guard\LabGuard.psm1') -Force
Assert-LabMachine -Role DC
Import-Module ActiveDirectory

$lab = Get-LabSetting
$company = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot 'company.psd1')
$people = @(Import-Csv -Path (Join-Path $PSScriptRoot 'users.csv'))

function Add-MissingUnit {
    param([string]$Name, [string]$Path)
    $found = Get-ADOrganizationalUnit -LDAPFilter "(ou=$Name)" -SearchBase $Path -SearchScope OneLevel
    if (-not $found) {
        New-ADOrganizationalUnit -Name $Name -Path $Path
        Write-Host "  added OU $Name"
    }
}

function Add-MissingGroup {
    param([string]$Name, [string]$Description, [string]$Path)
    if (-not (Get-ADGroup -LDAPFilter "(sAMAccountName=$Name)")) {
        New-ADGroup -Name $Name -SamAccountName $Name -GroupScope Global -GroupCategory Security `
            -Path $Path -Description $Description
        Write-Host "  added group $Name"
    }
}

function Read-StaffPassword {
    # One practice password for all 30 fake users. It is typed in, never stored in this repo.
    while ($true) {
        $first = Read-Host 'Choose one password for all fake users (12 characters or more)' -AsSecureString
        $second = Read-Host 'Type it again' -AsSecureString
        $plain = (New-Object Net.NetworkCredential('', $first)).Password
        $repeat = (New-Object Net.NetworkCredential('', $second)).Password
        $kinds = 0
        foreach ($pattern in '[a-z]', '[A-Z]', '[0-9]', '[^a-zA-Z0-9]') {
            if ($plain -cmatch $pattern) { $kinds++ }
        }
        if ($plain -cne $repeat) { Write-Host 'The two passwords are different. Try again.' -ForegroundColor Yellow }
        elseif ($plain.Length -lt 12) { Write-Host 'Too short. Use 12 characters or more.' -ForegroundColor Yellow }
        elseif ($kinds -lt 3) { Write-Host 'Mix small letters, capitals, digits and symbols (at least 3 kinds).' -ForegroundColor Yellow }
        else { return $first }
    }
}

$root = "OU=Larkmoor,$($lab.DomainDN)"
$staff = "OU=Staff,$root"
$groups = "OU=Groups,$root"

Write-Host 'Organizational units'
Add-MissingUnit -Name 'Larkmoor' -Path $lab.DomainDN
foreach ($unit in 'Staff', 'Groups', 'Workstations', 'Servers', 'Former staff') {
    Add-MissingUnit -Name $unit -Path $root
}
foreach ($department in $company.Departments) {
    Add-MissingUnit -Name $department.Name -Path $staff
}

Write-Host 'Groups'
Add-MissingGroup -Name 'GG-AllStaff' -Description 'Everyone at Larkmoor Games' -Path $groups
Add-MissingGroup -Name 'GG-IT-Helpdesk' -Description 'Administrators of the office PCs' -Path $groups
Add-MissingGroup -Name 'GG-VPN-Users' -Description 'Staff who may use the VPN' -Path $groups
foreach ($department in $company.Departments) {
    Add-MissingGroup -Name "GG-$($department.Name)" -Description "Staff of $($department.Title)" -Path $groups
}

Write-Host 'Users'
$missing = @($people | Where-Object { -not (Get-ADUser -LDAPFilter "(sAMAccountName=$($_.Username))") })
if ($missing.Count -gt 0) {
    $password = Read-StaffPassword
    foreach ($person in $missing) {
        $title = ($company.Departments | Where-Object { $_.Name -eq $person.Department }).Title
        $newUser = @{
            Name = "$($person.FirstName) $($person.LastName)"
            DisplayName = "$($person.FirstName) $($person.LastName)"
            GivenName = $person.FirstName
            Surname = $person.LastName
            SamAccountName = $person.Username
            UserPrincipalName = "$($person.Username)@$($lab.DomainName)"
            EmailAddress = "$($person.Username)@$($lab.DomainName)"
            Department = $title
            Title = $person.JobTitle
            Company = 'Larkmoor Games'
            OfficePhone = $person.Phone
            EmployeeID = $person.EmployeeId
            ScriptPath = "logon-$($person.Department).cmd"
            Path = "OU=$($person.Department),$staff"
            AccountPassword = $password
            Enabled = $true
        }
        New-ADUser @newUser
        Write-Host "  added $($person.Username)"
    }
}

foreach ($person in $people) {
    if ($person.Manager) { Set-ADUser -Identity $person.Username -Manager $person.Manager }
}

Write-Host 'Group members'
Add-ADGroupMember -Identity 'GG-AllStaff' -Members $people.Username
foreach ($department in $company.Departments) {
    $members = @(($people | Where-Object { $_.Department -eq $department.Name }).Username)
    Add-ADGroupMember -Identity "GG-$($department.Name)" -Members $members
}
Add-ADGroupMember -Identity 'GG-IT-Helpdesk' -Members 'alex.rowe', 'julia.novak', 'karim.mansour'
Add-ADGroupMember -Identity 'GG-VPN-Users' -Members 'elena.popescu', 'omar.khalil', 'priya.nair', 'julia.novak'

# New PCs land in the Workstations OU, so the company policies reach them.
$workstations = "OU=Workstations,$root"
& redircmp.exe $workstations | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Warning 'redircmp failed. New PCs will land in the default Computers folder.' }
$client = Get-ADComputer -LDAPFilter "(name=$($lab.ClientName))"
if ($client -and $client.DistinguishedName -notlike "*,$workstations") {
    Move-ADObject -Identity $client.DistinguishedName -TargetPath $workstations
    Write-Host "  moved $($lab.ClientName) to Workstations"
}

Write-Host "Done. $($people.Count) users are in the directory." -ForegroundColor Green
