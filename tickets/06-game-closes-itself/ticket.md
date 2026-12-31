# Ticket 06: game just closes, NO error, want refund

| | |
|---|---|
| **From** | mimi.plays, a player |
| **How it came in** | Player support form |
| **When** | Saturday 16:22 |
| **Difficulty** | Medium |

> i double click moorhop and nothing happens. no window no error nothing. i already reinstalled it TWO TIMES and i updated my graphics driver. it was fine last week. if you cant fix it i want my money back

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\06-game-closes-itself\break.ps1
```

**See the problem:** Sign in to LM-PC01 as any normal user, such as `LARKMOOR\ben.carter`, and start Moorhop. For this ticket, LM-PC01 is the player's home PC.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>What did you do in the game the last time it worked?</summary>

"i got a new ultrawide monitor so i played with the settings, then it went black and i closed it"

</details>

<details>
<summary>Can you send me the log file?</summary>

"where is that???" (Tell her where. The company information sheet has the path. Then read it yourself on LM-PC01.)

</details>

<details>
<summary>Did you delete the settings when you reinstalled?</summary>

"no? i just clicked uninstall and install again"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

No message on the screen doesn't mean no message anywhere. Where do programs write what they did?

</details>

<details>
<summary>Hint 2</summary>

Read the last lines of `%LOCALAPPDATA%\Moorhop\moorhop.log`.

</details>

<details>
<summary>Hint 3</summary>

Which file does the log blame? Why does that file survive a reinstall, and what does the game do if the file isn't there?

</details>

## You are done when

- Moorhop starts and shows the frog.
- You kept a copy of the broken file, or noted what was wrong in it.
- Your reply says in one sentence why reinstalling didn't help.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/06-game-closes-itself.md`.
2. Compare your work with [the solution](solution.md).
