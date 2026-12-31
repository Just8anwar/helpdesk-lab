# Ticket 12: helpdesk website is dead so i send email

| | |
|---|---|
| **From** | Yuki Tanaka, Player Support Agent |
| **How it came in** | Email |
| **When** | Friday 09:12 |
| **Difficulty** | Medium |

> Hello. The ticket website http://tickets.corp.larkmoor.test:8080 does not load, it just waits and then says it took too long. The intranet opens normally. My colleagues have the same. Did you change the address? I have 6 tickets to answer today. Thank you

## Start this ticket

On **LM-DC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\12-ticket-page-wont-open\break.ps1
```

**See the problem:** Open `http://tickets.corp.larkmoor.test:8080` on LM-PC01.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Can you try this address? http://10.20.30.20:8080</summary>

"Oh! That one works. Should I use it now?"

</details>

<details>
<summary>Since when?</summary>

"Since this morning. Yesterday evening was OK."

</details>

<details>
<summary>(You ask Noah) Did anything change in the network?</summary>

Noah: "I planned to move the ticket system to a new server and prepared some things yesterday. The move got cancelled."

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

The number works and the name doesn't. That already tells you which part of the network to look at.

</details>

<details>
<summary>Hint 2</summary>

Ask for the address behind the name: `nslookup tickets.corp.larkmoor.test`. Compare it with the company information sheet.

</details>

<details>
<summary>Hint 3</summary>

Fix the record in **DNS Manager** on LM-DC01. If the PC still goes to the old place, remember that PCs keep answers for a while.

</details>

## You are done when

- The page opens by name on LM-PC01.
- `nslookup` shows the right address.
- You told Yuki to go back to the name, because numbers can change.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/12-ticket-page-wont-open.md`.
2. Compare your work with [the solution](solution.md).
