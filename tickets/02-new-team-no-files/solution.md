# Solution 02

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** shared folders and groups · **Fix on:** LM-DC01

## Cause

HR changed Ethan's department and manager, but nobody changed his groups. Access to folders comes from groups. The department field is only text.

## How to find it

1. It works for Daniel and not for Ethan, so compare them:

   ```powershell
   Get-ADPrincipalGroupMembership ethan.brooks | Select-Object Name
   Get-ADPrincipalGroupMembership daniel.cho | Select-Object Name
   ```

2. Daniel is in `GG-Marketing`. Ethan is still in `GG-PlayerSupport`.
3. The folder is fine: `icacls C:\Shares\Marketing` lists `GG-Marketing`.

## Fix

Get a yes from Sofia first, because it is her department's folder. Then:

```powershell
Add-ADGroupMember -Identity GG-Marketing -Members ethan.brooks
Remove-ADGroupMember -Identity GG-PlayerSupport -Members ethan.brooks -Confirm:$false
Get-ADUser ethan.brooks | Move-ADObject -TargetPath 'OU=Marketing,OU=Staff,OU=Larkmoor,DC=corp,DC=larkmoor,DC=test'
```

The last line moves his account to the right place in AD, so he gets the policies of his new team.

Ethan must **sign out and sign in again**. Windows makes the list of your groups at sign-in and doesn't refresh it.

## Check

- He can save a file in S: (Marketing).
- `\\LM-DC01\PlayerSupport` now says access denied.

## Your reply should say

- He did nothing wrong.
- He has to sign out and in again.
- His old folder is closed now, and who to ask if he still needs something from it.

## In a real company

Removing old access matters as much as adding new access. People who change teams often keep every key they ever had, and auditors look for that. Don't give Ethan direct rights on the folder to be quick, because nobody will remember that exception.
