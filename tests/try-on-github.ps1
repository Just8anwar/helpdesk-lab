<#
    Runs the parts that work without a real domain on one of GitHub's throwaway Windows servers.
    It works on a copy of the repo where the guard is replaced, so the real guard has no way around it.
    It refuses to run anywhere except on GitHub.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'This test only runs on GitHub. Nothing was changed.'
}

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$copy = Join-Path $env:RUNNER_TEMP 'lab-copy'
Copy-Item -Path $repo -Destination $copy -Recurse -Force
$module = Join-Path $copy 'scripts\guard\LabGuard.psm1'
$text = (Get-Content -LiteralPath $module -Raw).Replace("NetBiosName = 'LARKMOOR'", 'NetBiosName = $env:COMPUTERNAME')
$text += "`r`nfunction Assert-LabMachine { param([string]`$Role, [string]`$Stage) }`r`nExport-ModuleMember -Function *`r`n"
Set-Content -LiteralPath $module -Value $text -Encoding ASCII

$script:failed = 0
function Write-Result {
    param([string]$Name, [bool]$Passed, [string]$Detail = '')
    if ($Passed) { Write-Host "ok    $Name" }
    else {
        Write-Host "FAIL  $Name  $Detail" -ForegroundColor Red
        $script:failed++
    }
}

# --- Shared folders: local groups stand in for the groups of the domain.
$company = Import-PowerShellDataFile (Join-Path $copy 'scripts\company\company.psd1')
$departments = @($company.Departments | ForEach-Object { $_.Name })
foreach ($group in @('AllStaff') + $departments) { New-LocalGroup -Name "GG-$group" | Out-Null }
& (Join-Path $copy 'scripts\company\02-Create-Shares.ps1')
& (Join-Path $copy 'scripts\company\02-Create-Shares.ps1')
foreach ($name in @('Company') + $departments) {
    Write-Result "share $name exists" ([bool](Get-SmbShare -Name $name -ErrorAction SilentlyContinue))
}
$rights = (& icacls.exe C:\Shares\Finance) -join "`n"
Write-Result 'only Finance, SYSTEM and Administrators can open Finance' ($rights -match 'GG-Finance:\(OI\)\(CI\)\(M\)' -and $rights -notmatch 'Users|Everyone') $rights

# --- DNS: the server role works without a domain.
Add-DnsServerPrimaryZone -Name 'corp.larkmoor.test' -ZoneFile 'corp.larkmoor.test.dns'
& (Join-Path $copy 'scripts\company\04-Create-DnsRecords.ps1')
& (Join-Path $copy 'scripts\company\04-Create-DnsRecords.ps1')
foreach ($record in $company.DnsRecords) {
    $answer = @((Resolve-DnsName -Name "$($record.Name).corp.larkmoor.test" -Type A -Server 127.0.0.1 -DnsOnly).IPAddress)
    Write-Result "DNS $($record.Name)" (($answer -join ',') -eq $record.Address) ($answer -join ',')
}

# --- The PC: printer and game. A local account stands in for the helpdesk group.
$clientScript = Join-Path $copy 'scripts\company\05-Setup-Client.ps1'
$text = (Get-Content -LiteralPath $clientScript -Raw) -replace '(?m)^\$helpdesk = .*$', "`$helpdesk = `"$env:COMPUTERNAME\$env:USERNAME`""
Set-Content -LiteralPath $clientScript -Value $text -Encoding ASCII
& $clientScript
& $clientScript
$printer = Get-Printer -Name 'Front Desk Printer'
Write-Result 'the printer uses the right port' ($printer.PortName -eq 'FRONTDESK')
Write-Result 'the port has the right address' ((Get-PrinterPort -Name FRONTDESK).PrinterHostAddress -eq '10.20.30.20')
Write-Result 'MoorGuard is running' ((Get-Service MoorGuard).Status -eq 'Running')

# A small web server stands in for lm-srv01, so the game can find its update server.
Add-Content -LiteralPath C:\Windows\System32\drivers\etc\hosts -Value "`r`n127.0.0.1 play.corp.larkmoor.test"
$web = Start-Job {
    $listener = New-Object Net.HttpListener
    $listener.Prefixes.Add('http://play.corp.larkmoor.test/')
    $listener.Start()
    while ($true) {
        $context = $listener.GetContext()
        $bytes = [Text.Encoding]::ASCII.GetBytes('1.4.2')
        $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        $context.Response.Close()
    }
}
Start-Sleep -Seconds 5
$game = 'C:\Program Files\Larkmoor Games\Moorhop\Moorhop.exe'
function Test-Game { return (Start-Process -FilePath $game -ArgumentList '/check' -Wait -PassThru).ExitCode }
Write-Result 'the game starts' ((Test-Game) -eq 0) (Get-Content "$env:LOCALAPPDATA\Moorhop\moorhop.log" -Tail 5 | Out-String)

$tickets = Join-Path $copy 'tickets'
if (Test-Path (Join-Path $PSScriptRoot 'try-tickets.ps1')) { . (Join-Path $PSScriptRoot 'try-tickets.ps1') }

$web | Stop-Job
Write-Host ''
if ($script:failed -gt 0) { Write-Host "$($script:failed) checks failed." -ForegroundColor Red; exit 1 }
Write-Host 'All checks passed.' -ForegroundColor Green
exit 0
