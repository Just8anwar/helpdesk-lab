# Solution 13

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** SSH keys and file permissions · **Fix on:** lm-srv01

## Cause

Omar ran `chmod 777` in his home folder. After that, every user on the server could write to his key file. SSH doesn't trust a key file that others can change, so it ignores it.

## How to find it

1. His key works on other servers, so the key and his PC are fine.
2. Connect as `labadmin`. Ask Omar to try again, and read what the server says about it:

   ```bash
   sudo journalctl -u ssh -n 20
   ```

   `Authentication refused: bad ownership or modes for file /home/omar/.ssh/authorized_keys`

3. Look at the permissions:

   ```bash
   sudo ls -la /home/omar/.ssh
   ```

   `drwxrwxrwx` for the folder and `-rw-rw-rw-` for the file mean that everybody can write there.

## Fix

```bash
sudo chmod 700 /home/omar/.ssh
sudo chmod 600 /home/omar/.ssh/authorized_keys
```

- `700` means that only Omar can open the folder.
- `600` means that only Omar can read and change the file.

If you repair only the file, SSH complains about the folder next. Repair both.

## Check

`ssh omar@lm-srv01.corp.larkmoor.test` connects without a password.

## Your reply should say

- He can connect again with the same key.
- The `chmod 777` command opened his key file to everybody, and SSH protects him from that.
- You don't turn on password login: a password can be guessed, and a key can't. Offer to look at the file he couldn't save, because that's his real problem.

## In a real company

While the file was open to everybody, somebody could have added their own key. Check that the file has only keys Omar knows: `sudo cat /home/omar/.ssh/authorized_keys`.

The user sees only "Permission denied (publickey)", which is vague on purpose, so attackers learn nothing. The real reason is always in the server's log.
