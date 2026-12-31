# Solution 05

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** DNS on a PC · **Fix on:** LM-PC01

## Cause

Somebody set the PC's DNS server to Google (`8.8.8.8`) by hand. Google knows public websites, but it has never heard of `intranet.corp.larkmoor.test`. Only the company's own DNS server knows that name.

## How to find it

1. Internet names work and company names fail. That smells like DNS.
2. `ipconfig /all` shows DNS servers `8.8.8.8` and `8.8.4.4`. The company sheet says `10.20.30.10`.
3. Prove it by asking both servers:

   ```powershell
   nslookup intranet.corp.larkmoor.test
   nslookup intranet.corp.larkmoor.test 10.20.30.10
   ```

   The first one fails and the second one answers `10.20.30.20`.

## Fix

With the mouse: `ncpa.cpl` **> right-click the adapter > Properties > Internet Protocol Version 4 > Obtain DNS server address automatically**.

With PowerShell, as administrator:

```powershell
$adapter = Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -like '10.20.30.*'
Set-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex -ResetServerAddresses
Clear-DnsClientCache
```

## Check

- `ipconfig /all` shows `10.20.30.10` as the DNS server.
- The intranet opens, and normal websites too.

## Your reply should say

- It works again, and what was changed back.
- The "faster" DNS setting can't find company pages, so please leave it on automatic on work PCs. It's fine at home.

## In a real company

A wrong DNS server breaks much more than web pages: signing in, network drives and company policies all use DNS to find the domain controller. Drive S: may still open for a while, because Windows has other ways to find a computer close by. That makes the problem look random.
