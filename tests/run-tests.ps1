<#
    Checks the kit itself. It changes nothing.
    -RunScripts also starts every script to prove that it refuses to run. Only GitHub's
    throwaway machines use that switch, so a mistake here could never hurt a real PC.
#>
[CmdletBinding()]
param([switch]$RunScripts)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$script:failed = 0
$onWindows = [Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT

function Write-Result {
    param([string]$Name, [bool]$Passed, [string]$Detail = '')
    if ($Passed) { Write-Host "ok    $Name" }
    else {
        Write-Host "FAIL  $Name  $Detail" -ForegroundColor Red
        $script:failed++
    }
}
function Get-ShortName { param([string]$Path) return $Path.Substring($repo.Length + 1).Replace('\', '/') }

$labScripts = @(Get-ChildItem -Path (Join-Path $repo 'scripts'), (Join-Path $repo 'tickets') -Recurse -Filter *.ps1)
$shellScripts = @(Get-ChildItem -Path (Join-Path $repo 'scripts'), (Join-Path $repo 'tickets'), (Join-Path $repo 'setup') -Recurse -Filter *.sh |
    Where-Object { $_.Name -ne 'lab-guard.sh' })

# 1. Every script is valid, plain ASCII, and asks the guard before it runs anything else.
foreach ($file in $labScripts) {
    $name = Get-ShortName $file.FullName
    $errors = $null
    $tree = [Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$null, [ref]$errors)
    Write-Result "$name can be read by PowerShell" ($errors.Count -eq 0) ($errors -join '; ')
    Write-Result "$name is plain ASCII" (-not ([IO.File]::ReadAllText($file.FullName) -cmatch '[^\x00-\x7F]'))

    $statements = @($tree.EndBlock.Statements | ForEach-Object { $_.Extent.Text })
    $role = '(DC|CLIENT|\$Role)'
    $safe = $statements.Count -gt 3 -and
        $statements[0] -eq '$ErrorActionPreference = ''Stop''' -and
        $statements[1] -match '^Import-Module \(Join-Path \$PSScriptRoot ''[.\\]+(scripts\\)?guard\\LabGuard\.psm1''\) -Force$' -and
        $statements[2] -match "^Assert-LabMachine -Role $role( -Stage (Register|BeforeDomain))?$"
    Write-Result "$name asks the guard first" $safe
    $weak = $statements.Count -gt 2 -and $statements[2] -match '-Stage' -and $name -notmatch '^scripts/setup/'
    Write-Result "$name uses the full check" (-not $weak)
}
foreach ($file in $shellScripts) {
    $lines = @(Get-Content $file.FullName | Where-Object { $_ -and $_ -notmatch '^\s*#' })
    $safe = $lines[0] -eq 'set -euo pipefail' -and $lines[1] -match '^here=' -and
        $lines[2] -match '^\. "\$here/.*lab-guard\.sh"$' -and $lines[3] -match '^assert_lab_machine( register)?$'
    Write-Result "$(Get-ShortName $file.FullName) asks the guard first" $safe
}

# 2. The guard says yes only to the right machine.
Import-Module (Join-Path $repo 'scripts/guard/LabGuard.psm1') -Force
function New-Fact {
    param([hashtable]$Change = @{})
    $facts = @{
        IsWindows = $true; IsAdmin = $true; Manufacturer = 'innotek GmbH'; Model = 'VirtualBox'
        ComputerName = 'LM-PC01'; DomainName = 'corp.larkmoor.test'; DomainRole = 1
        MachineId = 'AAAA-1111'; MarkerRole = 'CLIENT'; MarkerMachineId = 'AAAA-1111'
    }
    foreach ($key in $Change.Keys) { $facts[$key] = $Change[$key] }
    return [pscustomobject]$facts
}
function Test-Allowed { param($Facts, [string]$Role = 'CLIENT', [string]$Stage = 'Full') return @(Test-LabFact -Facts $Facts -Role $Role -Stage $Stage).Count -eq 0 }

$dc = @{ ComputerName = 'LM-DC01'; DomainRole = 5; MarkerRole = 'DC' }
Write-Result 'guard allows the lab PC' (Test-Allowed (New-Fact))
Write-Result 'guard allows the lab domain controller' (Test-Allowed (New-Fact $dc) -Role DC)
$realPc = @{ Manufacturer = 'Gigabyte Technology Co., Ltd.'; Model = 'B650 GAMING X AX V2' }
foreach ($stage in 'Register', 'BeforeDomain', 'Full') {
    $facts = New-Fact $realPc
    if ($stage -eq 'Register') { $facts.DomainRole = 0 }
    Write-Result "guard refuses a real PC with everything else faked ($stage)" (-not (Test-Allowed $facts -Stage $stage))
}
$refused = [ordered]@{
    'no administrator' = @{ IsAdmin = $false }
    'another computer name' = @{ ComputerName = 'GAMING-PC' }
    'no marker file' = @{ MarkerMachineId = ''; MarkerRole = '' }
    'a marker file from another machine' = @{ MarkerMachineId = 'BBBB-2222' }
    'an unknown machine ID' = @{ MachineId = '' }
    'a marker file for the other role' = @{ MarkerRole = 'DC' }
    'another domain' = @{ DomainName = 'corp.example.com' }
    'no domain' = @{ DomainName = 'WORKGROUP'; DomainRole = 0 }
    'an empty manufacturer' = @{ Manufacturer = ''; Model = '' }
    'a Microsoft laptop' = @{ Manufacturer = 'Microsoft Corporation'; Model = 'Surface Laptop 7' }
    'not Windows' = @{ IsWindows = $false }
}
foreach ($case in $refused.Keys) {
    Write-Result "guard refuses: $case" (-not (Test-Allowed (New-Fact $refused[$case])))
}
Write-Result 'guard refuses the PC script on the domain controller' (-not (Test-Allowed (New-Fact $dc)))
Write-Result 'guard refuses the server script on the PC' (-not (Test-Allowed (New-Fact) -Role DC))
Write-Result 'guard refuses to register a VM in another domain' (-not (Test-Allowed (New-Fact) -Stage Register))

# 3. The company data is complete.
$people = @(Import-Csv (Join-Path $repo 'scripts/company/users.csv'))
$company = Import-PowerShellDataFile (Join-Path $repo 'scripts/company/company.psd1')
$departments = @($company.Departments | ForEach-Object { $_.Name })
Write-Result '30 users' ($people.Count -eq 30)
Write-Result 'usernames are unique' (@($people.Username | Sort-Object -Unique).Count -eq 30)
Write-Result 'usernames fit in Windows (20 characters)' (@($people | Where-Object { $_.Username.Length -gt 20 }).Count -eq 0)
Write-Result 'every department exists' (@($people | Where-Object { $departments -notcontains $_.Department }).Count -eq 0)
Write-Result 'every manager exists' (@($people | Where-Object { $_.Manager -and $people.Username -notcontains $_.Manager }).Count -eq 0)

# 4. Every command and parameter exists. This needs the server tools, so it only runs on Windows.
if ($onWindows) {
    
    foreach ($file in $labScripts + @(Get-Item (Join-Path $repo 'scripts/guard/LabGuard.psm1'))) {
        $tree = [Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$null, [ref]$null)
        $local = @($tree.FindAll({ $args[0] -is [Management.Automation.Language.FunctionDefinitionAst] }, $true) | ForEach-Object { $_.Name })
        $problems = @()
        foreach ($command in $tree.FindAll({ $args[0] -is [Management.Automation.Language.CommandAst] }, $true)) {
            $commandName = $command.GetCommandName()
            if (-not $commandName -or $local -contains $commandName) { continue }
            $found = Get-Command -Name $commandName -ErrorAction SilentlyContinue
            if (-not $found) { $problems += "unknown command $commandName"; continue }
            if ($found.CommandType -eq 'Alias') { $found = $found.ResolvedCommand }
            if ($found.CommandType -eq 'Application') { continue }
            foreach ($element in $command.CommandElements) {
                if ($element -is [Management.Automation.Language.CommandParameterAst]) {
                    $parameter = $element.ParameterName
                    $known = @($found.Parameters.Keys | Where-Object { $_ -like "$parameter*" }).Count -gt 0
                    if (-not $known) { $problems += "$commandName has no -$parameter" }
                }
                elseif ($element -is [Management.Automation.Language.VariableExpressionAst] -and $element.Splatted) {
                    # Options that are collected in a table first, like @newUser.
                    $variable = $element.VariablePath.UserPath
                    $table = $tree.FindAll({ $args[0] -is [Management.Automation.Language.AssignmentStatementAst] }, $true) |
                        Where-Object { $_.Left.Extent.Text -eq "`$$variable" } | Select-Object -First 1
                    $keys = @($table.Find({ $args[0] -is [Management.Automation.Language.HashtableAst] }, $true).KeyValuePairs | ForEach-Object { $_.Item1.Extent.Text })
                    if ($keys.Count -eq 0) { $problems += "cannot read the options in @$variable" }
                    foreach ($key in $keys) {
                        if (-not $found.Parameters.ContainsKey($key)) { $problems += "$commandName has no -$key" }
                    }
                }
            }
        }
        Write-Result "$(Get-ShortName $file.FullName) uses real commands" ($problems.Count -eq 0) ($problems -join '; ')
    }
}

# 5. Every script refuses to run on this computer.
if ($RunScripts) {
    $engine = (Get-Process -Id $PID).Path
    foreach ($file in $labScripts) {
        $arguments = @('-NoProfile')
        if ($onWindows) { $arguments += '-ExecutionPolicy', 'Bypass' }
        $arguments += '-File', $file.FullName
        if ($file.Name -eq 'Register-LabMachine.ps1') { $arguments += '-Role', 'CLIENT' }
        $ErrorActionPreference = 'Continue'
        $output = (& $engine $arguments 2>&1 | Out-String)
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        $isRegister = $file.Name -eq 'Register-LabMachine.ps1' -and $onWindows
        if ($isRegister) { continue } # GitHub's Windows machine is a real VM, so this one only asks its question.
        Write-Result "$(Get-ShortName $file.FullName) refuses to run here" ($code -ne 0 -and $output -match 'STOPPED\. Nothing was changed') $output
    }
}

Write-Host ''
if ($script:failed -gt 0) { Write-Host "$($script:failed) checks failed." -ForegroundColor Red; exit 1 }
Write-Host 'All checks passed.' -ForegroundColor Green
exit 0
