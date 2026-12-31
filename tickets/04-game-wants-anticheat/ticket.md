# Ticket 04: Moorhop wont start!! error MH-101

| | |
|---|---|
| **From** | FrogLord_99, a player |
| **How it came in** | Player support form |
| **When** | Friday 21:07 |
| **Difficulty** | Easy |

> bro your game is broken. it worked yesterday and today its MoorGuard is not running error MH-101. restarted 4 times like it says. im not cheating i swear dont ban me. my friends are waiting PLEASE

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\04-game-wants-anticheat\break.ps1
```

**See the problem:** Sign in to LM-PC01 as any normal user, such as `LARKMOOR\ben.carter`, and start Moorhop. For this ticket, LM-PC01 is the player's home PC.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Did you install or change anything since yesterday?</summary>

"no nothing. well i ran a fps booster but that has nothing to do with it"

</details>

<details>
<summary>What is the booster called?</summary>

"UltraBoost 3000. it made a log or something in public documents"

</details>

<details>
<summary>Do other games work?</summary>

"yeah everything else is fine"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

Read the error again. It names the part that is missing.

</details>

<details>
<summary>Hint 2</summary>

An anti-cheat usually runs as a Windows service, in the background, before the game starts.

</details>

<details>
<summary>Hint 3</summary>

Look at the service in `services.msc`. Compare its **Startup type** with what the company information sheet says. The booster's log explains how it got there.

</details>

## You are done when

- Moorhop starts and shows the frog.
- It still starts after you restart LM-PC01.
- Your reply tells the player how to stop this from happening again.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/04-game-wants-anticheat.md`.
2. Compare your work with [the solution](solution.md).
