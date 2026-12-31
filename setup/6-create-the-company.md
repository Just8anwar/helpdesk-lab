# 6. Create the company

The office is built, but nobody works there yet. These scripts add 7 departments, 30 users, groups, shared folders, company rules, a printer and a small game.

Open each script before you run it. They are short, and reading them is a good way to learn what the buttons in Active Directory really do.

## On LM-DC01

Sign in as `LARKMOOR\Administrator` and open PowerShell **as administrator**:

```powershell
cd C:\helpdesk-lab-main\scripts\company
Set-ExecutionPolicy -Scope Process Bypass -Force
.\01-Create-Directory.ps1
.\02-Create-Shares.ps1
.\03-Create-Policies.ps1
.\04-Create-DnsRecords.ps1
```

| Script | What it does |
|---|---|
| `01-Create-Directory.ps1` | Makes the OUs (folders in AD), the groups and the 30 users. It asks you for **one password for all fake users**. |
| `02-Create-Shares.ps1` | Makes one shared folder per department and one for the whole company |
| `03-Create-Policies.ps1` | Sets password rules, account lockout, network drives and PC settings |
| `04-Create-DnsRecords.ps1` | Gives the Linux services names, such as `tickets.corp.larkmoor.test` |

> One password for everyone is only OK in a practice lab. In a real company, each person gets a different first password and must change it at first sign-in.

## On lm-srv01

Over SSH, as `labadmin`:

```bash
cd ~/helpdesk-lab && git pull
sudo bash scripts/linux/setup-server.sh
```

This adds the intranet page, a pretend printer, a VPN and an account for Omar the developer.

## On LM-PC01

Sign in as `LARKMOOR\Administrator` and open PowerShell **as administrator**:

```powershell
cd C:\helpdesk-lab-main\scripts\company
Set-ExecutionPolicy -Scope Process Bypass -Force
.\05-Setup-Client.ps1
```

This installs the Front Desk Printer and Moorhop, a tiny game for the game tickets. The game is built from the source code in [`scripts/game`](../scripts/game), so you can read exactly what it does. Restart the VM afterwards.

## Set up the VPN on LM-PC01

1. Sign in as `LARKMOOR\alex.rowe`. Alex is the helpdesk technician, so **this is you**.
2. Download the app from [wireguard.com/install](https://www.wireguard.com/install/) and install it.
3. Copy the VPN file from the server. In PowerShell:

   ```powershell
   scp labadmin@lm-srv01.corp.larkmoor.test:larkmoor-vpn.conf $HOME\Documents\
   ```

4. In WireGuard, choose **Import tunnel(s) from file**, pick `larkmoor-vpn.conf`, and select **Activate**.
5. Open `http://timesheets.corp.larkmoor.test` in Edge. You should see "You are connected to the VPN".
6. Delete both copies of the file, because it holds a secret key: the one in your Documents, and the one on the server (`rm ~/larkmoor-vpn.conf` as `labadmin`).

## Set up Omar's SSH key

Omar signs in to the server with a key instead of a password. A key has two halves: the **private** key stays on his PC, and the **public** key goes on the server.

1. On LM-PC01, sign in as `LARKMOOR\omar.khalil`.
2. In PowerShell, make the key. Press Enter for every question.

   ```powershell
   ssh-keygen -t ed25519
   Get-Content $HOME\.ssh\id_ed25519.pub
   ```

3. Copy the line that starts with `ssh-ed25519`.
4. Connect as the admin and add the key. Paste the line when it asks.

   ```powershell
   ssh labadmin@lm-srv01.corp.larkmoor.test
   ```

   ```bash
   sudo bash ~/helpdesk-lab/scripts/linux/add-ssh-key.sh omar
   exit
   ```

5. Test it: `ssh omar@lm-srv01.corp.larkmoor.test` must connect without a password.

## Check your work

On LM-DC01, this checks everything on the server side and changes nothing:

```powershell
.\06-Test-Company.ps1
```

Every line should say **OK**. Then sign in to LM-PC01 as `LARKMOOR\grace.mbeki` and check these by hand:

- Drives **P:** (Company) and **S:** (Finance) are in File Explorer.
- `\\LM-DC01\HR` says that Grace has no access.
- `http://intranet.corp.larkmoor.test` and `http://tickets.corp.larkmoor.test:8080` open.
- Moorhop starts, and the frog jumps when you press Space.
- A test page to the Front Desk Printer arrives on the server: `ls /var/spool/larkmoor-printer`

## Take the snapshot that matters most

Shut down all three VMs and take a snapshot of each one called **company ready**. You will go back to it whenever a ticket goes wrong.

> **Restore the domain controller and the PC together.** If you put only one of them back in time, they can stop trusting each other. The PC then says "the trust relationship failed".
