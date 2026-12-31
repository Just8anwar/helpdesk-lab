# Solution 12

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a wrong DNS record on the server · **Fix on:** LM-DC01

## Cause

Noah prepared a move that was cancelled. The name `tickets` already pointed to the new address, `10.20.30.21`, and there is no server at that address.

## How to find it

1. `http://10.20.30.20:8080` works, so the ticketing system is fine. Only the name goes wrong.
2. Ask for the address behind the name:

   ```powershell
   nslookup tickets.corp.larkmoor.test
   ```

   It says `10.20.30.21`. The company sheet says `10.20.30.20`.

3. Everybody gets the same wrong answer, so the mistake is on the DNS server and not on the PC. This is the difference with ticket 05.

## Fix

With the mouse, on LM-DC01: **DNS Manager > LM-DC01 > Forward Lookup Zones > corp.larkmoor.test > tickets > Properties**. Change the address to `10.20.30.20`.

With PowerShell, as administrator:

```powershell
$zone = 'corp.larkmoor.test'
Remove-DnsServerResourceRecord -ZoneName $zone -Name tickets -RRType A -Force
Add-DnsServerResourceRecordA -ZoneName $zone -Name tickets -IPv4Address 10.20.30.20
```

PCs keep an answer for up to an hour. On LM-PC01, clear it:

```powershell
ipconfig /flushdns
```

## Check

`nslookup` shows `10.20.30.20`, and the page opens by name.

## Your reply should say

- The page works again under the normal address.
- If it doesn't open yet, restart the PC. That clears the old answer too.
- Please use the name and not the number, because the number can change one day.

## In a real company

The number is a good way around while you fix the name, so tell people about it early. A cancelled change should be rolled back completely. Many teams keep a change list for this reason.
