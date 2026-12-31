# Ticket 01: cant log in!!!! meeting in 20 min

| | |
|---|---|
| **From** | Grace Mbeki, Finance Assistant |
| **How it came in** | Phone call, written down by the front desk |
| **When** | Monday 08:52 |
| **Difficulty** | Easy |

> hi its grace from finance, i cant get into my computer since this morning. i typed my password like 10 times and its the right one i SWEAR. now it says something about locked?? i have the budget meeting at 9:15 and the numbers are in my S drive. can someone just reset everything pls

## Start this ticket

On **LM-DC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\01-cant-log-in\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\grace.mbeki`.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>What exactly does the screen say?</summary>

"it says the account is currently locked out and may not be logged on to"

</details>

<details>
<summary>Can you give me your employee ID, so I know it's really you?</summary>

"uhh wait its on my badge... LM1009"

</details>

<details>
<summary>Did you change your password recently?</summary>

"no. oh but caps lock was on, i just saw the little light"

</details>

<details>
<summary>Does this happen on another PC too?</summary>

"i tried on Ingrids computer, same thing"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

The same message on two PCs means the problem is probably not in the PC. Where do user accounts live?

</details>

<details>
<summary>Hint 2</summary>

On LM-DC01, open **Active Directory Users and Computers** and find Grace. Look at the **Account** tab.

</details>

<details>
<summary>Hint 3</summary>

She knows her password, so you don't need a new one. What is the smallest change that lets her in?

</details>

## You are done when

- Grace can sign in to LM-PC01 with her old password.
- You checked who she is before you changed anything.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/01-cant-log-in.md`.
2. Compare your work with [the solution](solution.md).
