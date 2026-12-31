<#
    LabGuard: the safety check that every PowerShell script in this repo runs first.

    A script may only continue when ALL of these are true:
      1. It runs on Windows, as administrator.
      2. The computer is a virtual machine (a real PC reports its motherboard maker instead).
      3. The computer has the exact lab name (LM-DC01 or LM-PC01).
      4. A marker file exists that was made for this exact virtual machine.
      5. The computer belongs to the lab domain, with the right role.

    If one check fails, or cannot be answered, the script stops before it changes anything.
    There is no switch to turn this off.
#>

Set-StrictMode -Version 2.0

$script:DomainName = 'corp.larkmoor.test'
$script:NetworkPrefix = '10.20.30.'
$script:MarkerPath = 'C:\ProgramData\HelpdeskLab\lab-machine.json'
$script:Roles = @{
    DC     = @{ ComputerName = 'LM-DC01'; DomainRoles = @(4, 5); Label = 'the domain controller' }
    CLIENT = @{ ComputerName = 'LM-PC01'; DomainRoles = @(1); Label = 'the Windows 11 client' }
}

function Get-LabFact {
    <# Collects facts about this computer. Changes nothing. #>
    [CmdletBinding()]
    param()

    $facts = [ordered]@{
        IsWindows = ([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT)
        IsAdmin = $false
        Manufacturer = ''
        Model = ''
        ComputerName = ''
        DomainName = ''
        DomainRole = -1
        MachineId = ''
        MarkerRole = ''
        MarkerMachineId = ''
    }
    if (-not $facts.IsWindows) { return [pscustomobject]$facts }

    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    $facts.IsAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    $system = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    $product = Get-CimInstance -ClassName Win32_ComputerSystemProduct -ErrorAction Stop
    $facts.Manufacturer = [string]$system.Manufacturer
    $facts.Model = [string]$system.Model
    $facts.ComputerName = [string]$system.Name
    $facts.DomainName = [string]$system.Domain
    $facts.DomainRole = [int]$system.DomainRole
    $facts.MachineId = [string]$product.UUID

    if (Test-Path -LiteralPath $script:MarkerPath) {
        $marker = Get-Content -LiteralPath $script:MarkerPath -Raw -ErrorAction Stop | ConvertFrom-Json
        $facts.MarkerRole = [string]$marker.Role
        $facts.MarkerMachineId = [string]$marker.MachineId
    }
    return [pscustomobject]$facts
}

function Test-VirtualMachine {
    <# True only for the virtual machine makers listed here. Everything else counts as a real PC. #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([string]$Manufacturer, [string]$Model)

    if ($Manufacturer -eq 'innotek GmbH' -and $Model -eq 'VirtualBox') { return $true }
    if ($Manufacturer -eq 'Oracle Corporation' -and $Model -like 'VirtualBox*') { return $true }
    if ($Manufacturer -like 'VMware*' -and $Model -like 'VMware*') { return $true }
    if ($Manufacturer -eq 'Microsoft Corporation' -and $Model -eq 'Virtual Machine') { return $true }
    if ($Manufacturer -eq 'QEMU') { return $true }
    return $false
}

function Test-LabFact {
    <#
        Compares facts with the rules and returns one line per problem.
        No lines back means every check passed.

        Stage:
          Register     - first contact: it must be a virtual machine that is not in another domain
          BeforeDomain - name and marker must match, the lab domain does not exist yet
          Full         - everything must match (used by all company and ticket scripts)
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)] $Facts,
        [Parameter(Mandatory = $true)] [ValidateSet('DC', 'CLIENT')] [string]$Role,
        [ValidateSet('Register', 'BeforeDomain', 'Full')] [string]$Stage = 'Full'
    )

    $expected = $script:Roles[$Role]

    if (-not $Facts.IsWindows) {
        'This is not Windows.'
        return
    }
    if (-not $Facts.IsAdmin) {
        'PowerShell is not running as administrator.'
    }
    if (-not (Test-VirtualMachine -Manufacturer $Facts.Manufacturer -Model $Facts.Model)) {
        "This looks like a real PC, not a virtual machine ($($Facts.Manufacturer) $($Facts.Model))."
    }

    if ($Stage -eq 'Register') {
        if ($Facts.DomainRole -ne 0 -and $Facts.DomainRole -ne 2) {
            "This computer already belongs to a domain ($($Facts.DomainName))."
        }
        return
    }

    if ($Facts.ComputerName -ne $expected.ComputerName) {
        "The computer name is '$($Facts.ComputerName)', but this script only runs on '$($expected.ComputerName)'."
    }
    if ([string]::IsNullOrEmpty($Facts.MarkerMachineId)) {
        'The lab marker file is missing. Run scripts\setup\Register-LabMachine.ps1 in the virtual machine first.'
    }
    elseif ([string]::IsNullOrEmpty($Facts.MachineId) -or $Facts.MarkerMachineId -ne $Facts.MachineId) {
        'The lab marker file was made for a different computer.'
    }
    elseif ($Facts.MarkerRole -ne $Role) {
        "The lab marker file says this machine is '$($Facts.MarkerRole)', not '$Role'."
    }

    if ($Stage -eq 'Full') {
        if ($Facts.DomainName -ne $script:DomainName) {
            "This computer is in '$($Facts.DomainName)', not in the lab domain '$($script:DomainName)'."
        }
        if ($expected.DomainRoles -notcontains $Facts.DomainRole) {
            "This computer is not $($expected.Label) of the lab domain."
        }
    }
}

function Assert-LabMachine {
    <# Stops the calling script unless this is the right lab machine. #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] [ValidateSet('DC', 'CLIENT')] [string]$Role,
        [ValidateSet('Register', 'BeforeDomain', 'Full')] [string]$Stage = 'Full'
    )

    $problems = @(Test-LabFact -Facts (Get-LabFact) -Role $Role -Stage $Stage)
    if ($problems.Count -gt 0) {
        Write-Host ''
        Write-Host 'STOPPED. Nothing was changed on this computer.' -ForegroundColor Red
        Write-Host "This script only runs on $($script:Roles[$Role].Label) of the practice lab." -ForegroundColor Yellow
        foreach ($problem in $problems) { Write-Host "  - $problem" -ForegroundColor Yellow }
        Write-Host ''
        throw 'LabGuard: this is not the right lab machine.'
    }
}

function Get-LabSetting {
    <# Names that several scripts share, so they are written in one place. #>
    [CmdletBinding()]
    param()

    return [pscustomobject]@{
        DomainName = $script:DomainName
        NetBiosName = 'LARKMOOR'
        DomainDN = 'DC=corp,DC=larkmoor,DC=test'
        NetworkPrefix = $script:NetworkPrefix
        MarkerPath = $script:MarkerPath
        DcName = $script:Roles.DC.ComputerName
        ClientName = $script:Roles.CLIENT.ComputerName
        DcAddress = '10.20.30.10'
        LinuxAddress = '10.20.30.20'
        GatewayAddress = '10.20.30.1'
        VpnServerAddress = '10.99.0.1'
        LabFolder = 'C:\ProgramData\HelpdeskLab'
    }
}

Export-ModuleMember -Function Get-LabFact, Test-VirtualMachine, Test-LabFact, Assert-LabMachine, Get-LabSetting
