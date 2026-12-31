# 2. Build the domain controller, LM-DC01

This is the most important machine in the lab. It holds every user account and password, and it answers questions like "where is the server?" for the other machines.

**New words**

- **Active Directory (AD):** the list of all users, computers and groups in a company.
- **Domain:** the group of computers and users that one AD manages.
- **Domain controller (DC):** the server that runs AD.
- **DNS:** turns names like `lm-dc01` into addresses like `10.20.30.10`. AD does not work without it.
- **DHCP:** gives each computer its address automatically.

## Create the VM

In VirtualBox, select **New**:

| Setting | Value |
|---|---|
| Name | `LM-DC01` |
| ISO image | The Windows Server 2025 file |
| Unattended installation | **Off** (untick it) |
| Memory | 4096 MB |
| Processors | 2 |
| EFI | On |
| Disk | 60 GB |

After it is created, open **Settings > Network** and set **Attached to: NAT Network**, **Name: LarkmoorNet**.

## Install Windows Server

1. Start the VM. If it says "Press any key to boot from CD", click in the window and press a key.
2. Choose the edition **Windows Server 2025 Standard Evaluation (Desktop Experience)**. Without "Desktop Experience" you get a server with no windows or menus.
3. Install it on the empty disk.
4. Choose a password for **Administrator** and keep it in your password manager. Don't reuse a real one.
5. Sign in. To send Ctrl+Alt+Del to the VM, use **Input > Keyboard > Insert Ctrl-Alt-Del** in the VM's menu.
6. Install the display tools: **Devices > Insert Guest Additions CD image**, then run the installer from the CD drive in File Explorer and restart.

## Give it a fixed address

Servers keep the same address, so other computers can always find them. **In LM-DC01:**

1. Press Windows+R, type `ncpa.cpl` and press Enter.
2. Right-click the network adapter, then **Properties > Internet Protocol Version 4 > Properties**.
3. Fill it in:

| Setting | Value |
|---|---|
| IP address | `10.20.30.10` |
| Subnet mask | `255.255.255.0` |
| Default gateway | `10.20.30.1` |
| Preferred DNS server | `1.1.1.1` (only until the domain exists) |

Open Edge and load any website to check that the internet works.

## Download this repo and register the machine

**In LM-DC01**, right-click Start, open **Terminal (Admin)** or **PowerShell (Admin)**, and run:

```powershell
hostname
Set-ExecutionPolicy -Scope Process Bypass -Force
Invoke-WebRequest https://github.com/Just8anwar/helpdesk-lab/archive/refs/heads/main.zip -OutFile $env:TEMP\lab.zip -UseBasicParsing
Expand-Archive $env:TEMP\lab.zip C:\ -Force
Get-ChildItem C:\helpdesk-lab-main -Recurse | Unblock-File
cd C:\helpdesk-lab-main
.\scripts\setup\Register-LabMachine.ps1 -Role DC
```

The first line shows the computer name. If it shows your real PC's name, you are in the wrong window.

The last line gives the VM its lab name and makes the marker file for the safety check. Restart the VM when it tells you to.

> `Set-ExecutionPolicy -Scope Process` allows scripts only in that one window. You need to run that line again each time you open a new PowerShell window for the lab.

## Create the domain

Do it with the mouse the first time, because you will see what each part is called.

**In LM-DC01:**

1. Open **Server Manager** and choose **Manage > Add Roles and Features**.
2. Select **Next** until **Server Roles**. Tick **Active Directory Domain Services**, then **Add Features**.
3. Select **Next** until **Install**, and wait for it to finish.
4. Select the yellow flag at the top, then **Promote this server to a domain controller**.
5. Choose **Add a new forest** and type `corp.larkmoor.test`.
6. Choose a recovery password (it's called DSRM) and save it in your password manager.
7. Check that the NetBIOS name is `LARKMOOR`. Change it if it isn't.
8. Keep the other defaults. You can ignore the yellow warning about DNS delegation.
9. Select **Install**. The server restarts by itself.

The fast way, for when you rebuild the lab, is `.\scripts\setup\Install-Domain.ps1`.

After the restart, sign in as `LARKMOOR\Administrator` with the same password.

## Add DHCP

**In LM-DC01**, as administrator:

```powershell
cd C:\helpdesk-lab-main
Set-ExecutionPolicy -Scope Process Bypass -Force
.\scripts\setup\Install-NetworkServices.ps1
```

This installs DHCP, and tells DNS to ask the internet about names it doesn't know.

## Check your work

Still in LM-DC01:

```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName
Resolve-DnsName lm-dc01.corp.larkmoor.test
Resolve-DnsName microsoft.com
Get-DhcpServerv4Scope
```

You should see `corp.larkmoor.test`, `LARKMOOR`, the address `10.20.30.10`, some addresses for microsoft.com, and one scope called "Larkmoor office".

Run Windows Update, restart, then take a snapshot called **clean domain**.

> In a real company you would almost never sign in to a domain controller to do daily work. You would use admin tools from your own PC. The lab does it here to save memory.

Next: [build the Windows 11 PC](3-windows-client.md)
