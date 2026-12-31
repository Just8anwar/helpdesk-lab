# Ticket 07: Intranet page is GONE

| | |
|---|---|
| **From** | Amina Haddad, HR Manager |
| **How it came in** | Phone call |
| **When** | Monday 08:05 |
| **Difficulty** | Medium |

> Good morning, the intranet does not open. It says the connection was refused. On Friday it was fine. I have to publish the new holiday calendar before 10 because everybody is asking me about it. Is the server hacked?

## Start this ticket

On **lm-srv01**, over SSH as `labadmin`:

```bash
cd ~/helpdesk-lab
sudo bash tickets/07-intranet-is-gone/break.sh
```

**See the problem:** Open `http://intranet.corp.larkmoor.test` on LM-PC01.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Is it only you, or also other people?</summary>

"My whole team. And Ben says that Moorhop hangs while it connects."

</details>

<details>
<summary>Did anybody work on the server?</summary>

"Noah stayed late on Friday, I think. Ask him."

</details>

<details>
<summary>(You ask Noah) Did you change something on lm-srv01?</summary>

Noah: "I only made the web config prettier. I didn't restart anything, so it can't be that."

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

It fails for everybody, so it isn't Amina's PC. "Refused" means the server answered, but nothing was listening. Which program should be listening?

</details>

<details>
<summary>Hint 2</summary>

Connect to lm-srv01 with SSH. Ask the web server how it feels: `systemctl status nginx`.

</details>

<details>
<summary>Hint 3</summary>

`sudo nginx -t` checks the settings and names the file and the line. The mistake is often at the end of the line *before* the one you look at.

</details>

## You are done when

- The intranet opens on LM-PC01.
- `sudo nginx -t` says that the test is successful.
- You know why it broke on Monday although Noah changed the file on Friday.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/07-intranet-is-gone.md`.
2. Compare your work with [the solution](solution.md).
