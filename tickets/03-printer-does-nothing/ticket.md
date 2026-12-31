# Ticket 03: PRINTER

| | |
|---|---|
| **From** | Chloe Fournier, HR and Front Desk Assistant |
| **How it came in** | Email from her phone |
| **When** | Tuesday 13:40 |
| **Difficulty** | Easy |

> the printer is broken again. i press print and nothing happens. i turned the printer off and on, i turned MY COMPUTER off and on. a visitor is standing here waiting for his badge form. help

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\03-printer-does-nothing\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\chloe.fournier` and try to print from Notepad.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Is there an error message?</summary>

"in word the printer list is just empty. it had like 3 printers yesterday"

</details>

<details>
<summary>Can other people print on that printer?</summary>

"Lucas just printed something, so yes"

</details>

<details>
<summary>Did anything change on your PC?</summary>

"some guy from a computer magazine video said to turn off things for more speed so maybe that??"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

Lucas can print, so the printer is fine. The problem is on Chloe's PC.

</details>

<details>
<summary>Hint 2</summary>

When *all* printers disappear at once, think about the one Windows part that every printer needs.

</details>

<details>
<summary>Hint 3</summary>

Open `services.msc` as administrator. One service should be running and isn't. Why didn't the restart bring it back?

</details>

## You are done when

- The Front Desk Printer is back in the list.
- A test page arrives on the server: `ls /var/spool/larkmoor-printer` on lm-srv01.
- It still works after you restart LM-PC01.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/03-printer-does-nothing.md`.
2. Compare your work with [the solution](solution.md).
