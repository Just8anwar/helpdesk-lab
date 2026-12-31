# Ticket 08: my computer is dying

| | |
|---|---|
| **From** | Oscar Lindgren, Graphic Designer |
| **How it came in** | Chat message |
| **When** | Thursday 11:48 |
| **Difficulty** | Medium |

> hi, since this morning my pc is SO slow. opening a folder takes forever and the mouse kind of jumps. i closed photoshop and chrome, still slow. can i get a new pc? this one is trash. i have a deadline at 5

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\08-pc-is-so-slow\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\oscar.lindgren` and use it for a minute.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Did you restart it?</summary>

"yes twice. its fast for like a minute and then slow again"

</details>

<details>
<summary>Did you install anything new?</summary>

"nope. i mean only ColorPick, a free thing to pick colors, a guy on a forum recommended it"

</details>

<details>
<summary>Is it slow in one program or everywhere?</summary>

"everywhere"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

Don't guess. Task Manager shows which part is busy: processor, memory, disk or network.

</details>

<details>
<summary>Hint 2</summary>

Sort by CPU in the **Details** tab. The program name alone tells you little, so add the **Command line** column. You may need to open Task Manager as administrator.

</details>

<details>
<summary>Hint 3</summary>

If you end it, it comes back after the next sign-in. Something starts it. Where can Windows start programs by itself, apart from the Startup apps list?

</details>

## You are done when

- The processor is calm when nobody uses the PC.
- It stays calm after you restart and sign in again.
- You decided what to do with the program, and you can explain why.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/08-pc-is-so-slow.md`.
2. Compare your work with [the solution](solution.md).
