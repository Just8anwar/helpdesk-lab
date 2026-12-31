# Solution 09

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a shared folder that is gone for a whole team · **Fix on:** LM-DC01

## Cause

Julia removed the share `Finance` by mistake while she cleaned up. The folder and its files are still on the server. Only the "door" from the network is gone.

## How to find it

1. Everyone in Finance is affected and nobody else. So look at the server, not at the PCs.
2. On LM-DC01, compare the list with the company information sheet:

   ```powershell
   Get-SmbShare
   Get-ChildItem C:\Shares\Finance
   ```

   `Finance` is missing from the first list. The second command shows that the files are safe.

Tell Robert **now** that the files are safe, and that you are working on it. Then fix it.

## Fix

As administrator, make the share again with the same rules as the other folders:

```powershell
New-SmbShare -Name Finance -Path C:\Shares\Finance -Description 'Files of Finance' `
    -FullAccess 'BUILTIN\Administrators' -ChangeAccess 'NT AUTHORITY\Authenticated Users' `
    -FolderEnumerationMode AccessBased
```

You didn't lose the rules about who can open the folder. Those are NTFS permissions, and they stay on the folder itself. Check them with `icacls C:\Shares\Finance`.

## Check

- Tomasz signs out and in again, and drive S: is back.
- Sign in as Grace and as Chloe. Grace gets in and Chloe doesn't.

## Your reply should say

- The drive is back, and no file was lost.
- What each person has to do: sign out and in again.
- What happened, in one honest sentence, and that IT will be more careful. Leave out names.

## In a real company

This is high priority: a whole team can't work, and there is a deadline with money. If you don't have rights on the server, pass it on **at once** and phone the person. Don't only send a ticket. For the deadline, somebody with rights can copy the payroll file to Tomasz while the share is being repaired.
