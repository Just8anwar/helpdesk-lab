# Part of try-on-github.ps1. For each ticket that works without a domain:
# check that it works, break it, check that it is broken, run the fix from the solution, check again.

function Test-Ticket {
    param([string]$Folder, [scriptblock]$Works, [scriptblock]$Fix)
    try {
        Write-Result "$Folder works before" (& $Works)
        & (Join-Path $copy "tickets\$Folder\break.ps1")
        Write-Result "$Folder is broken by its script" (-not (& $Works))
        & $Fix
        Write-Result "$Folder is repaired by its solution" (& $Works)
    }
    catch { Write-Result "$Folder runs without errors" $false ($_ | Out-String) }
}

function Test-Port { param([string]$Address) return [bool](Get-Printer 'Front Desk Printer' | Where-Object { (Get-PrinterPort -Name $_.PortName).PrinterHostAddress -eq $Address }) }
function Get-TicketAddress { return (@((Resolve-DnsName -Name 'tickets.corp.larkmoor.test' -Type A -Server 127.0.0.1 -DnsOnly).IPAddress) -join ',') }

Test-Ticket -Folder '03-printer-does-nothing' -Works { (Get-Service Spooler).Status -eq 'Running' } -Fix {
    Set-Service -Name Spooler -StartupType Automatic
    Start-Service -Name Spooler
}

Test-Ticket -Folder '04-game-wants-anticheat' -Works { (Test-Game) -eq 0 } -Fix {
    Set-Service -Name MoorGuard -StartupType Automatic
    Start-Service -Name MoorGuard
}

$route = Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object RouteMetric | Select-Object -First 1
$own = Get-NetIPAddress -InterfaceIndex $route.InterfaceIndex -AddressFamily IPv4 | Select-Object -First 1
$prefix = $own.IPAddress -replace '\d+$', ''
$module = Join-Path $copy 'scripts\guard\LabGuard.psm1'
(Get-Content -LiteralPath $module -Raw).Replace("'10.20.30.'", "'$prefix'") | Set-Content -LiteralPath $module -Encoding ASCII
Test-Ticket -Folder '05-only-google-works' -Works {
    (Get-DnsClientServerAddress -InterfaceIndex $route.InterfaceIndex -AddressFamily IPv4).ServerAddresses -notcontains '8.8.8.8'
} -Fix {
    $adapter = Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -like "$prefix*"
    Set-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex -ResetServerAddresses
    Clear-DnsClientCache
}

Test-Ticket -Folder '06-game-closes-itself' -Works { (Test-Game) -eq 0 } -Fix {
    Rename-Item 'C:\ProgramData\Larkmoor Games\Moorhop\settings.ini' 'settings-old.ini'
}

Test-Ticket -Folder '08-pc-is-so-slow' -Works {
    Start-Sleep -Seconds 15
    -not (Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
            Where-Object { $_.CommandLine -like '*ColorPick*' -and ($_.UserModeTime / 1e7) -gt 5 })
} -Fix {
    Stop-ScheduledTask -TaskName 'ColorPick Updater'
    Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
        Where-Object CommandLine -like '*ColorPick*' |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
    Unregister-ScheduledTask -TaskName 'ColorPick Updater' -Confirm:$false
    Remove-Item 'C:\ProgramData\ColorPick' -Recurse
}

Test-Ticket -Folder '09-finance-has-no-drive' -Works { [bool](Get-SmbShare -Name Finance -ErrorAction SilentlyContinue) } -Fix {
    New-SmbShare -Name Finance -Path C:\Shares\Finance -Description 'Files of Finance' `
        -FullAccess 'BUILTIN\Administrators' -ChangeAccess 'NT AUTHORITY\Authenticated Users' `
        -FolderEnumerationMode AccessBased | Out-Null
}

# The firewall ignores traffic that stays inside one computer, so this ticket needs a server outside.
# Any answer counts, even "page not found", because it proves that the game got through.
Get-NetFirewallProfile | Set-NetFirewallProfile -Enabled True
$outside = @((Resolve-DnsName -Name 'example.com' -Type A | Where-Object { $_.Type -eq 'A' }).IPAddress)[0]
$hosts = 'C:\Windows\System32\drivers\etc\hosts'
(Get-Content -LiteralPath $hosts) -replace '^127\.0\.0\.1 play', "$outside play" | Set-Content -LiteralPath $hosts -Encoding ASCII
Clear-DnsClientCache
function Get-GameAnswer {
    [void](Test-Game)
    $line = Get-Content "$env:LOCALAPPDATA\Moorhop\moorhop.log" -Tail 1
    Write-Host "      $line"
    return $line
}
Test-Ticket -Folder '11-game-stuck-connecting' -Works { (Get-GameAnswer) -match 'answered|returned an error' } -Fix {
    Write-Result 'the log says that access is forbidden' ((Get-GameAnswer) -match 'forbidden')
    Disable-NetFirewallRule -DisplayName 'HomeShield Family - blocked app 0x4D48'
}

Test-Ticket -Folder '12-ticket-page-wont-open' -Works { (Get-TicketAddress) -eq '10.20.30.20' } -Fix {
    $zone = 'corp.larkmoor.test'
    Remove-DnsServerResourceRecord -ZoneName $zone -Name tickets -RRType A -Force
    Add-DnsServerResourceRecordA -ZoneName $zone -Name tickets -IPv4Address 10.20.30.20
}

Test-Ticket -Folder '14-prints-never-arrive' -Works { Test-Port '10.20.30.20' } -Fix {
    Get-PrintJob -PrinterName 'Front Desk Printer' | Remove-PrintJob
    Set-Printer -Name 'Front Desk Printer' -PortName 'FRONTDESK'
    Remove-PrinterPort -Name 'RECEPTION-NEW'
}
