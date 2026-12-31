# Solution 03

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** printing · **Fix on:** LM-PC01

## Cause

The **Print Spooler** service was stopped and set to **Disabled**. Every printer in Windows needs it, so all printers disappeared.

## How to find it

1. Lucas can print, so the printer and the network are fine.
2. All printers are gone at once, also the PDF one. That points to the spooler.
3. On LM-PC01, open PowerShell as administrator with Alex's account:

   ```powershell
   Get-Service Spooler | Select-Object Status, StartType
   ```

   It says `Stopped` and `Disabled`. A disabled service doesn't start after a restart, so restarting the PC didn't help.

## Fix

With the mouse: `services.msc` **> Print Spooler > Startup type: Automatic > Apply > Start**.

With PowerShell:

```powershell
Set-Service -Name Spooler -StartupType Automatic
Start-Service -Name Spooler
```

## Check

- Print a test page as Chloe. It arrives in `/var/spool/larkmoor-printer` on lm-srv01.
- Restart the PC. The service must be running again.

## Your reply should say

- It works, and she can print the badge form now.
- It was a Windows setting on her PC, not the printer.
- Please ask the helpdesk before following "make your PC faster" videos.

## In a real company

A visitor is waiting, so offer a way around first: "Send it to me, I'll print it for you." Then repair it.

If the spooler keeps crashing, a broken print job is often stuck in it. Stop the service, delete the files in `C:\Windows\System32\spool\PRINTERS`, and start it again.
