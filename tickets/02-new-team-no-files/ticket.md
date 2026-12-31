# Ticket 02: i moved to marketing but cant open the marketing stuff

| | |
|---|---|
| **From** | Ethan Brooks, moved from Player Support to Marketing |
| **How it came in** | Ticket form |
| **When** | Tuesday 10:14 |
| **Difficulty** | Easy |

> Hey! So I started in marketing yesterday (yay). HR said everything is changed in the computer but when I click the S drive it says I dont have permission?? Sofia wants me to edit the launch plan today. My old support folder still works weirdly. Did I break something

## Start this ticket

On **LM-DC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\02-new-team-no-files\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\ethan.brooks` and open `\\LM-DC01\Marketing`.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>What does the message say?</summary>

"S drive is not accessible, access is denied"

</details>

<details>
<summary>Can other people in Marketing open the folder?</summary>

"yeah Daniel is in there right now"

</details>

<details>
<summary>Who is your new manager?</summary>

"Sofia Marino"

</details>

<details>
<summary>(You ask Sofia) Is it OK if Ethan gets access to the Marketing folder?</summary>

Sofia: "Yes please, he is on my team since Monday. Thanks for asking."

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

It works for Daniel but not for Ethan. What is different between those two people?

</details>

<details>
<summary>Hint 2</summary>

Compare their accounts in **Active Directory Users and Computers**. The **Member Of** tab is the interesting one.

</details>

<details>
<summary>Hint 3</summary>

Windows reads your groups when you sign in. After you change them, Ethan has to do something too. And should he still see the support files?

</details>

## You are done when

- Ethan can open the Marketing folder and save a file there.
- Ethan can no longer open the Player Support folder.
- You have a yes from Sofia, and it is written in the ticket.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/02-new-team-no-files.md`.
2. Compare your work with [the solution](solution.md).
