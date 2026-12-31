# Ticket 11: stuck on connecting forever

| | |
|---|---|
| **From** | DadOfThree, a player |
| **How it came in** | Player support form |
| **When** | Sunday 19:45 |
| **Difficulty** | Medium |

> Hello, I bought Moorhop for my kids. It opens a small window "Connecting to the Larkmoor servers" and stays there. I waited 20 minutes. Our internet is fine, Netflix works. Are your servers down? The kids are crying (really).

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\11-game-stuck-connecting\break.ps1
```

**See the problem:** Sign in to LM-PC01 as any normal user, such as `LARKMOOR\ben.carter`, and start Moorhop. For this ticket, LM-PC01 is the player's home PC.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Is any security or parental control software installed?</summary>

"Yes, HomeShield Family, since yesterday. It protects the kids."

</details>

<details>
<summary>Can you open this page in your browser? http://play.corp.larkmoor.test/moorhop/version.txt</summary>

"It shows 1.4.2, nothing else."

</details>

<details>
<summary>Do other online games work?</summary>

"The kids only play this one."

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

First find out which side has the problem. The browser test tells you if the server is up and reachable from his house.

</details>

<details>
<summary>Hint 2</summary>

The browser gets through and the game doesn't. Read the game's log. The error text is different from a server that is down.

</details>

<details>
<summary>Hint 3</summary>

Something on this PC says no to one program only. Look at the *outbound* rules in Windows Defender Firewall with Advanced Security (`wf.msc`).

</details>

## You are done when

- Moorhop connects and shows the frog.
- The firewall is still on.
- Your reply explains it without blaming him.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/11-game-stuck-connecting.md`.
2. Compare your work with [the solution](solution.md).
