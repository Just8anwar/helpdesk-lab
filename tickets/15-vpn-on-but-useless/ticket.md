# Ticket 15: VPN is green but nothing works

| | |
|---|---|
| **From** | Elena Popescu, Gameplay Programmer, works from home |
| **How it came in** | Phone call |
| **When** | Friday 16:10 |
| **Difficulty** | Hard |

> Hi, the VPN app says Active and it's green, but the time sheet page just loads and loads. I must send my hours today or I get paid next month. I turned the VPN off and on and restarted the laptop. My internet is good, we're on a video call right now.

## Start this ticket

Do [Set up the VPN](../../setup/6-create-the-company.md#set-up-the-vpn-on-lm-pc01) first, if you skipped it.

On **lm-srv01**, over SSH as `labadmin`:

```bash
cd ~/helpdesk-lab
sudo bash tickets/15-vpn-on-but-useless/break.sh
```

**See the problem:** Check that the tunnel is active in the WireGuard app on LM-PC01, then open `http://timesheets.corp.larkmoor.test`.

The break script and the solution give the answer away, so don't open them yet.

## Ask first

Write down your own questions before you open these.

<details>
<summary>Did it work yesterday?</summary>

"Yes, yesterday morning it was fine."

</details>

<details>
<summary>In the VPN app, what is the address of your laptop, and what is the latest handshake?</summary>

"Addresses 10.99.0.2/32. Latest handshake: 40 seconds ago."

</details>

<details>
<summary>(You ask Noah) Did anybody change the VPN?</summary>

Noah: "I made a list of all VPN addresses yesterday and corrected a few on the server. Now they are nice and tidy."

</details>

## Hints

Open one at a time, only when you are stuck.

<details>
<summary>Hint 1</summary>

The app is green and there is a recent handshake. So the two sides know each other, and the keys are right. The problem comes after that.

</details>

<details>
<summary>Hint 2</summary>

Look at the other end. On lm-srv01, run `sudo wg show`. What does the server think Elena's address is?

</details>

<details>
<summary>Hint 3</summary>

WireGuard throws away traffic from an address that isn't on its list for that person. The list is in `/etc/wireguard/wg0.conf`.

</details>

## You are done when

- The time sheet page opens on LM-PC01 with the VPN on.
- The address on the server is the same as on Elena's PC.
- You told Noah, so it doesn't happen to the next person.

## Afterwards

1. Write it up: copy [the template](../../writeups/TEMPLATE.md) to `writeups/15-vpn-on-but-useless.md`.
2. Compare your work with [the solution](solution.md).
