# Ticket 14: i print and print and nothing comes

| | |
|---|---|
| **From** | Ingrid Solberg, Accountant |
| **How it came in** | Phone call |
| **When** | Thursday 09:55 |
| **Difficulty** | Medium |

> Hello, this is Ingrid. I sent my report to the front desk printer five times now. My computer says nothing is wrong, or it says printing, but no paper comes out. Chloe at the front desk says her prints come out fine. Is my report stuck somewhere?

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\14-prints-never-arrive\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\ingrid.solberg` and print something from Notepad to the Front Desk Printer.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Do you see your documents in the print queue?</summary>

"Yes, five times the same one. It says error now."

</details>

<details>
<summary>Did the printer move or change?</summary>

"Somebody from IT was here yesterday to connect us to a new printer, but then it never came."

</details>

<details>
<summary>Can you print on another printer?</summary>

"To PDF works."

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

Printing in general works, and the printer works for Chloe. So the jobs leave the PC, but where do they go?

</details>

<details>
<summary>Hint 2</summary>

Open **Printer properties > Ports**. Which address does the PC send to? Compare it with the company information sheet.

</details>

<details>
<summary>Hint 3</summary>

Before you point the printer to the right place, think about the five copies that are waiting.

</details>

## You are done when

- A new test page arrives on the server: `ls /var/spool/larkmoor-printer` on lm-srv01.
- Ingrid doesn't get five copies of the same report.
- The printer uses the address from the company information sheet.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/14-prints-never-arrive.md`.
2. Compare your work with [the solution](solution.md).
