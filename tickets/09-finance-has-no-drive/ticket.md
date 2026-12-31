# Ticket 09: URGENT payroll!! S drive missing for everyone

| | |
|---|---|
| **From** | Robert Finch, Finance Manager |
| **How it came in** | Phone call |
| **When** | Wednesday 14:20 |
| **Difficulty** | Medium |

> This is Robert in Finance. NOBODY in my team can open the S drive since lunch. Tomasz has to send the payroll file to the bank before 16:00 or 30 people don't get paid. The P drive works. Please tell me the files are not deleted.

## Start this ticket

On **LM-DC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\09-finance-has-no-drive\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\tomasz.zielinski`. If you were already signed in, sign out first.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>What do you see when you open it?</summary>

"The S drive isn't even there any more. If I type the address, Windows says it cannot access LM-DC01\Finance."

</details>

<details>
<summary>Do other departments have the same problem?</summary>

"HR says theirs is fine."

</details>

<details>
<summary>(You ask Julia, the system administrator) Did you change anything on the file server?</summary>

Julia: "I cleaned up some old shares at lunch. Why, is something missing?"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

One department, all people, everything else works. So it isn't a PC, a password or the network.

</details>

<details>
<summary>Hint 2</summary>

Look at the server's list of shared folders: `Get-SmbShare` on LM-DC01. Compare it with the company information sheet.

</details>

<details>
<summary>Hint 3</summary>

A shared folder is only a door to a real folder. If the door is gone, check if the room behind it is still there: `C:\Shares`.

</details>

## You are done when

- Tomasz can open drive S: and the payroll file after he signs in again.
- People outside Finance still can't open it.
- You told Robert early on that the files are safe. Users need to hear that before the fix is ready.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/09-finance-has-no-drive.md`.
2. Compare your work with [the solution](solution.md).
