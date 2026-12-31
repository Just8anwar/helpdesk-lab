# Ticket 05: internet half broken??

| | |
|---|---|
| **From** | Daniel Cho, Community Manager |
| **How it came in** | Chat message |
| **When** | Wednesday 09:31 |
| **Difficulty** | Medium |

> yo quick one. youtube works, google works, discord works. but the intranet says "cant reach this page" and the helpdesk page too, thats why im writing here lol. wifi is full bars. restarting did nothing

## Start this ticket

Sign in to LM-PC01 once as `LARKMOOR\daniel.cho` **before** you break it. Windows then remembers him and lets him in, even when it can't find the server.

On **LM-PC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\tickets\05-only-google-works\break.ps1
```

**See the problem:** Sign in to LM-PC01 as `LARKMOOR\daniel.cho` and open `http://intranet.corp.larkmoor.test`.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Does the intranet work for the people next to you?</summary>

"yea Leila has it open"

</details>

<details>
<summary>Did you change any network settings?</summary>

"my cousin set some dns thing yesterday, he said it makes games faster"

</details>

<details>
<summary>What does the browser say exactly?</summary>

"hmmm cant reach this page. check if there is a typo. DNS_PROBE something"

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

Websites on the internet open, so the cable and the router are fine. Only *company* names fail.

</details>

<details>
<summary>Hint 2</summary>

Which part of the network turns a name into an address? Look at the last lines of `ipconfig /all`.

</details>

<details>
<summary>Hint 3</summary>

Compare the DNS server on this PC with the company information sheet. Then ask both: `nslookup intranet.corp.larkmoor.test` and `nslookup intranet.corp.larkmoor.test 10.20.30.10`.

</details>

## You are done when

- The intranet opens on LM-PC01.
- The PC gets its DNS server automatically again.
- Normal websites still work.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/05-only-google-works.md`.
2. Compare your work with [the solution](solution.md).
