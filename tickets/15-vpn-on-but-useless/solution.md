# Solution 15

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a VPN that connects but passes nothing · **Fix on:** lm-srv01

## Cause

Noah "tidied up" the VPN addresses and typed `10.99.0.12` for Elena. Her PC uses `10.99.0.2`. The server throws away everything from an address that isn't on its list for that key.

## How to find it

1. The app shows a recent **handshake**. So the internet, the server's address and the keys are all fine.
2. The numbers for sent data go up, and received stays very small. Her traffic goes in, and nothing comes back.
3. On lm-srv01, look at the other end:

   ```bash
   sudo wg show
   ```

   The line `allowed ips: 10.99.0.12/32` doesn't fit her address `10.99.0.2`.

## Fix

```bash
sudo nano /etc/wireguard/wg0.conf
```

Under `# Elena Popescu, office PC`, change `AllowedIPs = 10.99.0.12/32` to `AllowedIPs = 10.99.0.2/32`. Save, then:

```bash
sudo systemctl restart wg-quick@wg0
```

On LM-PC01, turn the tunnel off and on, so it connects again at once.

## Check

- `http://timesheets.corp.larkmoor.test` opens with the VPN on.
- It doesn't open with the VPN off. That proves that the VPN does its job.

## Your reply should say

- She can send her hours now.
- The mistake was on the company side, and her laptop and internet are fine.
- If it's close to the deadline, that you told Finance about the delay. She was worried about her pay.

## In a real company

"The VPN is connected" and "the VPN works" are two different things. For any VPN, check in this order: can I reach the server, does it accept my key or password, do I get an address, and does traffic come back?

A restart of the VPN service disconnects everybody for a moment. In a big company you would announce it or wait for a quiet hour.
