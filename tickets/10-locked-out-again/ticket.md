# Ticket 10: locked out AGAIN (3rd time today)

| | |
|---|---|
| **From** | Carla Nunes, Player Support Agent |
| **How it came in** | Ticket form, sent from a colleague's PC |
| **When** | Thursday 15:02 |
| **Difficulty** | Hard |

> You guys unlocked my account at 10, at 12 and at 2 and its locked AGAIN. I changed my password on Monday like the computer told me to and I type it correctly!!! I didnt even touch the keyboard the last time, I was at lunch. Please fix it for real this time, not just unlock

## Start this ticket

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\10-locked-out-again\break.ps1
```

**See the problem:** Run the break script while you are signed in to LM-PC01 as `LARKMOOR\Administrator`. Then unlock Carla on LM-DC01 and wait a few minutes.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Where do you use your work account? Phone, laptop, other PCs?</summary>

"only this PC. no phone"

</details>

<details>
<summary>Did you ever set up something that runs by itself?</summary>

"hmm in october I made a thing that uploads our weekly report. I forgot about it honestly"

</details>

<details>
<summary>When did you change your password?</summary>

"monday. the problems started tuesday I think"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

She wasn't at the keyboard, so something else is using her old password. Unlocking her account treats the symptom and not the cause.

</details>

<details>
<summary>Hint 2</summary>

The domain controller writes down every lockout. Look for event **4740** in the Security log on LM-DC01. It names the computer that the wrong password came from.

</details>

<details>
<summary>Hint 3</summary>

Now search that computer for places that store a password: saved credentials, network drives, services and scheduled tasks. Which of them runs every few minutes?

</details>

## You are done when

- Carla's account is unlocked and stays unlocked for 15 minutes.
- You can name the computer and the exact thing that locked it.
- Her weekly report has a plan, because you turned off the thing that uploads it.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/10-locked-out-again.md`.
2. Compare your work with [the solution](solution.md).
