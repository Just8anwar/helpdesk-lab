# Ticket 13: server says permission denied

| | |
|---|---|
| **From** | Omar Khalil, Game Developer |
| **How it came in** | Chat message |
| **When** | Tuesday 17:26 |
| **Difficulty** | Hard |

> hey, ssh to lm-srv01 stopped working for me: omar@lm-srv01: Permission denied (publickey). same laptop, same key as always. the build has to go out tonight. can you just turn on password login for me? thats faster

## Start this ticket

Do [Set up Omar's SSH key](../../setup/6-create-the-company.md#set-up-omars-ssh-key) first, if you skipped it.

On **lm-srv01**, over SSH as `labadmin`:

```bash
cd ~/helpdesk-lab
sudo bash tickets/13-server-says-denied/break.sh
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\omar.khalil` and run `ssh omar@lm-srv01.corp.larkmoor.test`.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>What was the last thing you did on the server?</summary>

"i got an error saving a file in my home folder so i pasted some chmod command from a forum. it fixed the file"

</details>

<details>
<summary>Which command was it?</summary>

"something with 777"

</details>

<details>
<summary>Can you connect to other servers with the same key?</summary>

"yes works everywhere else"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

The key is fine, because it works on other servers. So lm-srv01 refuses it. Does the server say why?

</details>

<details>
<summary>Hint 2</summary>

You can still connect as `labadmin`. Let Omar try again, then read `sudo journalctl -u ssh -n 20`.

</details>

<details>
<summary>Hint 3</summary>

SSH ignores a key file that other people could change. Look at `sudo ls -la /home/omar/.ssh` and find out who may write there.

</details>

## You are done when

- Omar can connect with his key.
- Password sign-in for Omar is still off, and you can explain why you said no to that.
- Nobody but Omar can write to his `.ssh` folder.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/13-server-says-denied.md`.
2. Compare your work with [the solution](solution.md).
