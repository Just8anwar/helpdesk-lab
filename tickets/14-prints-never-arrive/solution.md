# Solution 14

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a printer with the wrong address · **Fix on:** LM-PC01

## Cause

Somebody prepared Ingrid's PC for a new printer that never came. Her "Front Desk Printer" now sends to `10.20.30.99`, where nothing answers.

## How to find it

1. Chloe's prints come out, so the printer works. Ingrid's PDF printer works, so Windows printing works.
2. See where the PC sends the jobs: **Settings > Bluetooth & devices > Printers & scanners > Front Desk Printer > Printer properties > Ports**. Or:

   ```powershell
   Get-Printer 'Front Desk Printer' | Select-Object Name, PortName, JobCount
   Get-PrinterPort | Select-Object Name, PrinterHostAddress
   ```

   The printer uses the port `RECEPTION-NEW` (`10.20.30.99`). The company sheet says `10.20.30.20`, which is the port `FRONTDESK`.

3. Prove it:

   ```powershell
   Test-NetConnection 10.20.30.99 -Port 9100
   Test-NetConnection 10.20.30.20 -Port 9100
   ```

## Fix

As administrator, first delete the waiting copies. Then point the printer to the right place:

```powershell
Get-PrintJob -PrinterName 'Front Desk Printer' | Remove-PrintJob
Set-Printer -Name 'Front Desk Printer' -PortName 'FRONTDESK'
Remove-PrinterPort -Name 'RECEPTION-NEW'
```

If a job doesn't want to go away, restart the spooler: `Restart-Service Spooler`.

## Check

Ingrid prints **one** test page, and it arrives in `/var/spool/larkmoor-printer` on lm-srv01.

## Your reply should say

- It works now, and she can print her report again, once.
- The five old copies are deleted, so she doesn't have to worry about them.
- Finance prints can be private. Tell her that nothing came out anywhere, so no copies are lying around.

## In a real company

Printers get their address from DHCP or from a list, and it can change after a move. The good way is a print server or a DNS name for each printer, so you change it in one place and not on every PC.
