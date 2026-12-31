# Solution 10

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** an account that keeps locking · **Fix on:** LM-PC01, then LM-DC01

## Cause

In October, Carla made a scheduled task that uploads her weekly report. Her old password is written in it. She changed her password on Monday, and since then the task tries the old one every few minutes and locks her account.

## How to find it

1. She was at lunch when it happened, so it wasn't her typing. Some program has an old password.
2. On LM-DC01, find out which computer the wrong passwords come from:

   ```powershell
   Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4740 } -MaxEvents 5 |
       Select-Object TimeCreated,
           @{ Name = 'User'; Expression = { $_.Properties[0].Value } },
           @{ Name = 'FromComputer'; Expression = { $_.Properties[1].Value } }
   ```

   It should say `carla.nunes` and `LM-PC01`.

3. On LM-PC01, check the usual hiding places, one by one:

   - **Credential Manager**, signed in as Carla
   - network drives: `net use`
   - services that run as a user: the **Log On As** column in `services.msc`
   - scheduled tasks: `Get-ScheduledTask -TaskPath '\'`

4. The task "Weekly Support Report" starts `C:\ProgramData\SupportReports\upload.cmd`. Open that file in Notepad, and there are her name and the old password.

## Fix

First stop the cause. On LM-PC01, as administrator:

```powershell
Unregister-ScheduledTask -TaskName 'Weekly Support Report' -Confirm:$false
Remove-Item 'C:\ProgramData\SupportReports' -Recurse
```

Then unlock her. On LM-DC01:

```powershell
Unlock-ADAccount -Identity carla.nunes
```

In the other order, the account can lock again before you are done.

## Check

Wait 15 minutes, then:

```powershell
Get-ADUser carla.nunes -Properties LockedOut, BadLogonCount
```

`LockedOut` must be `False`, and the number must not go up.

## Your reply should say

- Sorry that it took several tries, and that this time you found the cause.
- What it was: her own report upload still used the old password.
- The upload is off, and what happens with the report from now on.

## In a real company

- A password in a script file can be read by others. Somebody should set up the upload again with a **service account**, which is an account made for one job.
- Phones are the most common cause of this problem. They keep trying an old email password.
- Three unlocks in one day is a pattern. Read the old tickets of a user before you start.
