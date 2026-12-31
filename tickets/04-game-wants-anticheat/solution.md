# Solution 04

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a game that doesn't launch · **Fix on:** LM-PC01

## Cause

A "booster" tool stopped the anti-cheat service `MoorGuard` and set it to **Disabled**. The game refuses to start without it. Restarting didn't help, because a disabled service stays off.

## How to find it

1. The error names the part: "MoorGuard anti-cheat is not running".
2. Ask what changed. "Nothing" often becomes "well, I ran a booster".
3. The booster wrote a log: `C:\Users\Public\Documents\UltraBoost-log.txt`. It says that it turned off MoorGuard.
4. Check the service:

   ```powershell
   Get-Service MoorGuard | Select-Object Status, StartType
   ```

## Fix

With the mouse: `services.msc` **> MoorGuard anti-cheat > Startup type: Automatic > Apply > Start**.

With PowerShell, as administrator:

```powershell
Set-Service -Name MoorGuard -StartupType Automatic
Start-Service -Name MoorGuard
```

## Check

The game starts, also after a restart.

## Your reply should say

- He is not banned, and the error has nothing to do with cheating. He is worried about that, so say it first.
- The steps, one per line, with the exact names he will see on his screen.
- The booster caused it. If he runs it again, the error comes back.

## The same problem in real games

Riot's Vanguard works the same way. Its service is called `vgc`, and Riot's own fix for some errors includes setting it to start automatically:

- [Error VAN -79](https://support.riotgames.com/en-us/riot/performance/error-van--79): restart, check the Windows clock, set the `vgc` service to Automatic
- [Error VAN 1067](https://support.riotgames.com/en-us/riot/performance/error-van-1067): update Windows, unplug controllers, set the service to start automatically
- [Error VAN 9003](https://support.riotgames.com/en-us/riot/client/error-van-9003): Secure Boot is off, so the fix is in the BIOS and not in Windows

Ask every player about boosters, "debloat" scripts and custom Windows versions. They turn off services, and the user has often forgotten about it.
