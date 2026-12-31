# Solution 08

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a slow PC · **Fix on:** LM-PC01

## Cause

The free tool ColorPick added a scheduled task that runs at every sign-in. It starts a hidden script that keeps the whole processor busy.

## How to find it

1. **Task Manager > Performance** shows the processor close to 100%. Memory and disk are fine.
2. In the **Details** tab, sort by CPU. `powershell.exe` is at the top, and it runs as SYSTEM.
3. Right-click a column title, choose **Select columns** and add **Command line**. It shows `C:\ProgramData\ColorPick\updater.ps1`.
4. "Fast for a minute after a restart" means that something starts it at sign-in. It isn't in **Startup apps**, so look in **Task Scheduler**:

   ```powershell
   Get-ScheduledTask -TaskPath '\' | Select-Object TaskName, State
   ```

## Fix

As administrator:

```powershell
Stop-ScheduledTask -TaskName 'ColorPick Updater'
Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
    Where-Object CommandLine -like '*ColorPick*' |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Unregister-ScheduledTask -TaskName 'ColorPick Updater' -Confirm:$false
Remove-Item 'C:\ProgramData\ColorPick' -Recurse
```

Ending only the process is not enough, because it comes back at the next sign-in.

## Check

Restart, sign in as Oscar, wait two minutes and look at Task Manager again. The processor should be calm.

## Your reply should say

- The PC is fine and doesn't need to be replaced.
- ColorPick was using all the power in the background, and it's gone.
- Offer a safe way to pick colors. Photoshop can do it, and Microsoft PowerToys has a free color picker.

## In a real company

Unknown software that runs as SYSTEM and hides its window can be malware. The right step is to report it to the security team **before** you delete it, because they may want to look at it. In a write-up, say that you would do this.

You know this kind of work from tuning gaming PCs. The difference at a helpdesk is that you find the one cause and write it down, and you don't "optimize" the rest.
