# 3. Build the Windows 11 PC, LM-PC01

This is the PC that your fake users complain about. Start `LM-DC01` first and leave it running, because it gives this PC its address.

## Create the VM

| Setting | Value |
|---|---|
| Name | `LM-PC01` |
| ISO image | The Windows 11 Enterprise file |
| Version | Windows 11 (64-bit) |
| Unattended installation | **Off** (untick it) |
| Memory | 6144 MB |
| Processors | 4 |
| Disk | 64 GB |

In **Settings > System**, check that **TPM** is 2.0 and that **Secure Boot** and **EFI** are on. Windows 11 needs them, and VirtualBox sets them when you pick the Windows 11 version.

In **Settings > Network**, choose **NAT Network** and **LarkmoorNet**.

## Install Windows 11

1. Start the VM and install Windows on the empty disk.
2. When it asks how you want to set up the device, choose **work or school**.
3. On the sign-in page, choose **Sign-in options > Domain join instead**.
4. Create a local account called `labuser` with a password you save.
5. Install the Guest Additions, like you did on the server, and restart.

> **If "Domain join instead" is missing:** Microsoft's download page says that this evaluation needs a Microsoft account, and Microsoft keeps changing this screen. Sign in with a Microsoft account to finish the setup. Then create the local account in **Settings > Accounts > Other users**, and make it an administrator.

## Check the network

**In LM-PC01**, open PowerShell and run:

```powershell
ipconfig /all
```

- The IPv4 address should be between `10.20.30.100` and `10.20.30.200`.
- The DNS server should be `10.20.30.10`.

If the address starts with `169.254`, the PC got no answer from DHCP. Check that LM-DC01 is running and that both VMs use LarkmoorNet.

## Download this repo and register the machine

**In LM-PC01**, open PowerShell **as administrator**:

```powershell
hostname
Set-ExecutionPolicy -Scope Process Bypass -Force
Invoke-WebRequest https://github.com/Just8anwar/helpdesk-lab/archive/refs/heads/main.zip -OutFile $env:TEMP\lab.zip -UseBasicParsing
Expand-Archive $env:TEMP\lab.zip C:\ -Force
Get-ChildItem C:\helpdesk-lab-main -Recurse | Unblock-File
cd C:\helpdesk-lab-main
.\scripts\setup\Register-LabMachine.ps1 -Role CLIENT
```

Restart the VM when it tells you to.

## Join the domain

Joining connects this PC to the company, so any employee can sign in to it.

**In LM-PC01:**

1. Press Windows+R, type `sysdm.cpl` and press Enter.
2. Select **Change**, choose **Domain** and type `corp.larkmoor.test`.
3. Sign in as `LARKMOOR\Administrator`.
4. You should see "Welcome to the corp.larkmoor.test domain". Restart.

At the sign-in screen, choose **Other user** and sign in as `LARKMOOR\Administrator` once.

## Check your work

**In LM-PC01:**

```powershell
(Get-CimInstance Win32_ComputerSystem).Domain
Test-ComputerSecureChannel
```

You should see `corp.larkmoor.test` and `True`.

Take a snapshot called **joined to domain**.

Next: [build the Linux server](4-linux-server.md)
