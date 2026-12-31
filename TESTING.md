# What was tested, and what wasn't

Claude wrote this kit and tested it on 31 December 2026, without access to a Windows PC or to VirtualBox. So some parts ran for real, and others were only checked on paper. This page says which is which.

## Not tested

Expect small problems here, and check the result of each step.

- **The whole lab together.** Nobody has built the three VMs from this guide yet. Menus in VirtualBox, Windows and GLPI can look different.
- **Everything that needs a real domain.** These scripts passed all the checks below, but never ran against a real Active Directory:
  - `Install-Domain.ps1` and `Install-NetworkServices.ps1`
  - `01-Create-Directory.ps1`, `03-Create-Policies.ps1` and `06-Test-Company.ps1`
  - tickets 01, 02 and 10
- **Windows 11 26H2.** The PC scripts ran on Windows Server 2025. The setup screen "Domain join instead" may be missing, and the guide says what to do then.
- **A print job from Windows to the pretend printer.** Both ends were tested, but not together.
- **The WireGuard app on Windows.** The VPN was tested with a Linux computer as Elena's PC.
- **The game's windows on a real Windows screen.** Its checks ran on Windows. The drawing was only looked at on Linux.
- **The safety check saying yes on a real lab VM with Windows.** It was tested with made-up facts. Saying no was tested for real.
- **The downloads.** The official pages were read, but no ISO was downloaded. The Microsoft pages were stored copies from 27 October 2026.

## Tested for real

| What | Where | Result |
|---|---|---|
| Every script refuses to run on the wrong computer | GitHub's Windows and Ubuntu machines, plus an Ubuntu 26.04 container | All stopped and changed nothing. `Register-LabMachine.ps1` is the exception on GitHub's Windows machine: that machine is a real VM, so the script was only tested on Linux. |
| `setup-server.sh`, `add-ssh-key.sh`, `register-lab-machine.sh` | Ubuntu 26.04 container | Work, and are safe to run twice |
| Tickets 07, 13 and 15 | Ubuntu 26.04 containers | Worked, broke, and got fixed by the solution |
| GLPI ticketing system | GitHub's Ubuntu machine | GLPI 12.0.3 started and showed its sign-in page |
| `install-glpi.sh` | Ubuntu 26.04 container | Worked up to the download of GLPI, which the test network blocked |
| Shared folders, DNS records, printer and game | GitHub's Windows Server 2025 machine | Work, and are safe to run twice |
| Tickets 03, 04, 05, 06, 08, 09, 11, 12 and 14 | GitHub's Windows Server 2025 machine | Worked, broke, and got fixed by the solution. For ticket 11, a website on the internet stood in for the game server. |

On GitHub's Windows machine, local groups stood in for the domain groups, and the safety check was replaced in a throwaway copy of the scripts. The real safety check has no switch to turn it off.

## Checked without running

- Every PowerShell command and option in the scripts exists on Windows Server 2025, in Windows PowerShell 5.1.
- PSScriptAnalyzer and ShellCheck, two tools that look for mistakes in scripts, found nothing to fix. Three style rules of PSScriptAnalyzer are turned off.
- The safety check refuses a real PC with a Gigabyte B650 board, even when its name, domain and marker file are all faked.

## The tests run by themselves

GitHub repeats these tests after every change. You see the result under **Actions**. You never need to run them on your own PC.

## If something doesn't work

1. Copy the exact error message, and note which VM and which step it was.
2. Go back to the last snapshot before you try something else.
3. Fixing a broken lab is good practice too. If you solve it, write it down like a ticket.
