# Solution 11

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a game that doesn't launch · **Fix on:** LM-PC01

## Cause

The parental control program HomeShield made a firewall rule that blocks Moorhop from going online. Everything else is allowed, so Netflix and the browser work.

## How to find it

1. The version page opens in his browser. So the server is up, and his internet reaches it.
2. The game's log (`%LOCALAPPDATA%\Moorhop\moorhop.log`) says error MH-303, and that access to the socket was **forbidden by its access permissions**. A server that is down gives "no connection could be made" or a timeout. "Forbidden" means that this PC blocked it.
3. Open `wf.msc` as administrator, choose **Outbound Rules** and look for rules with a red sign. Or ask PowerShell:

   ```powershell
   Get-NetFirewallRule -Direction Outbound -Action Block -Enabled True | Select-Object DisplayName, Description
   ```

## Fix

Turn off this one rule:

```powershell
Disable-NetFirewallRule -DisplayName 'HomeShield Family - blocked app 0x4D48'
```

A real parental control app would make the rule again. So the proper fix for the player is to **allow Moorhop inside HomeShield**.

## Check

The game connects and starts. `Get-NetFirewallProfile | Select-Object Name, Enabled` still says `True` for all three.

## Your reply should say

- The servers are fine, and so is his internet.
- HomeShield did what it's made for: it blocks new games until a parent allows them.
- How to allow Moorhop, in short steps. Don't tell him to turn off HomeShield or the firewall.

## The same problem in real games

"Works in the browser, not in the game" nearly always means a firewall, an antivirus or a VPN on the same PC. Ask which security programs are installed, and add an **exception for the game**. Never tell people to leave their protection off. If they turn it off for a one-minute test, tell them to turn it on again and check that they did.
