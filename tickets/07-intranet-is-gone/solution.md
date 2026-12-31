# Solution 07

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a Linux service that doesn't start · **Fix on:** lm-srv01

## Cause

Noah edited the web server's settings on Friday and lost a semicolon. The running server didn't notice, because it only reads the file when it starts. After the restart, it found the mistake and refused to start.

## How to find it

1. Everybody has the problem, so look at the server. "Connection refused" means that lm-srv01 is up, but no program is listening for web pages.
2. Connect with `ssh labadmin@lm-srv01.corp.larkmoor.test` and ask for the status:

   ```bash
   systemctl status nginx
   sudo nginx -t
   ```

3. `nginx -t` gives the answer:

   `directive "index" is not terminated by ";" in /etc/nginx/sites-enabled/larkmoor-intranet:8`

   It points to line 8, but the mistake is on line 6. The program only notices the missing `;` when it reads on.

## Fix

```bash
sudo nano /etc/nginx/sites-available/larkmoor-intranet
```

Change `index index.html` to `index index.html;`. Save with Ctrl+O and Enter, and close with Ctrl+X. Then test **before** you start it:

```bash
sudo nginx -t && sudo systemctl restart nginx
```

## Check

- `systemctl status nginx` says `active (running)`.
- The intranet opens on LM-PC01, and Moorhop connects.

## Your reply should say

- It works again, and she can publish the calendar.
- Nobody hacked the server. It was a typing mistake in a settings file.
- Talk to Noah privately, and don't blame him in the reply to Amina.

## In a real company

Always test settings with the program's own check (`nginx -t`, `sshd -t`) and restart right after a change, while you still remember what you changed. In many companies, a first-line technician finds this and passes it to the server team with the exact error message. That is good work too.
