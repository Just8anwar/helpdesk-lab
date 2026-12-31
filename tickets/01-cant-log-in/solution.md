# Solution 01

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** account lockout · **Fix on:** LM-DC01

## Cause

Caps Lock was on. Grace typed a wrong password more than 5 times, so the domain locked her account.

## How to find it

1. The message says "locked out", and it happens on two PCs. So look at the account and not at the PC.
2. Check who is calling. Compare the employee ID she gives you with the one in AD (LM1009).
3. On LM-DC01, look at the account:

   ```powershell
   Get-ADUser grace.mbeki -Properties LockedOut, LastBadPasswordAttempt, BadLogonCount, EmployeeID
   ```

4. Every lockout is also in the Security log, as event **4740**.

## Fix

With the mouse: **Active Directory Users and Computers > Larkmoor > Staff > Finance > Grace Mbeki > Properties > Account**. Tick **Unlock account** and select **OK**.

With PowerShell:

```powershell
Unlock-ADAccount -Identity grace.mbeki
```

Don't reset the password. She knows it, and a new one makes more work for both of you.

## Check

Grace signs in with her old password and Caps Lock off.

## Your reply should say

- Her account is open again, and she can use the same password.
- Why it happened, in one friendly line about Caps Lock.
- What to do if it locks again.

## In a real company

This is the most common ticket on many helpdesks. The unlock takes seconds, so the skill is in checking who is calling. Attackers phone helpdesks and pretend to be stressed employees.
