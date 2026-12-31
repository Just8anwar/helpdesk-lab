# Set up the lab

You will build three virtual machines (VMs) that act like a small office. A VM is a computer that runs inside a window on your real PC. You can break it without breaking your PC.

Plan an afternoon for the first time. Most of it is waiting for downloads and installs.

## The network you are building

| Machine | Job | Address | Memory | Processors | Disk |
|---|---|---|---|---|---|
| `LM-DC01` | Windows Server: user accounts (Active Directory), DNS, DHCP, shared folders | `10.20.30.10` | 4 GB | 2 | 60 GB |
| `LM-PC01` | Windows 11: the PC that your fake users sit at | Automatic, from LM-DC01 | 6 GB | 4 | 64 GB |
| `lm-srv01` | Ubuntu Server: ticketing system, company web page, VPN | `10.20.30.20` | 4 GB | 2 | 40 GB |

Together they use 14 GB of memory, so a PC with 32 GB can run all three. Disks grow as they fill. Keep about 80 GB free (an estimate, not a measured number).

- **Domain:** `corp.larkmoor.test`. The ending `.test` is reserved for testing, so it can never clash with a real website.
- **Short domain name:** `LARKMOOR`
- **Way out to the internet:** `10.20.30.1`, which VirtualBox provides

## Downloads

Claude checked these against the official pages on 31 December 2026. The copies of the two Microsoft pages it could read were from 27 October 2026. If a newer version is out, use it.

| What | Version checked | Official page | Good to know |
|---|---|---|---|
| VirtualBox | 7.2.24 | [virtualbox.org/wiki/Downloads](https://www.virtualbox.org/wiki/Downloads) | Runs the VMs. You don't need the Extension Pack. |
| Windows Server evaluation | 2025, 64-bit ISO | [Microsoft Evaluation Center](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2025) | Free for 180 days. Connect it to the internet within 10 days so it can activate. |
| Windows 11 Enterprise evaluation | 26H2, 64-bit ISO | [Microsoft Evaluation Center](https://www.microsoft.com/en-us/evalcenter/download-windows-11-enterprise) | Free for 90 days. Take "Enterprise", not "Enterprise LTSC". |
| Ubuntu Server | 26.04.1 LTS | [ubuntu.com/download/server](https://ubuntu.com/download/server) | About 3 GB. |
| GLPI ticketing system | 12.0 | [glpi-project.org](https://www.glpi-project.org/en/downloads/) | A script downloads it for you in step 5. |
| WireGuard for Windows | 1.1.1 | [wireguard.com/install](https://www.wireguard.com/install/) | The VPN app. You install it later, inside `LM-PC01`. |

Pick **English (United States)** for both Windows downloads. Microsoft asks for a name and email before the download starts.

> **The free periods start when you install, not when you download.** Install Windows when you have time to use the lab.

## Steps

Do them in this order, because each one needs the one before.

1. [Install VirtualBox and create the network](1-virtualbox.md)
2. [Build the domain controller, LM-DC01](2-domain-controller.md)
3. [Build the Windows 11 PC, LM-PC01](3-windows-client.md)
4. [Build the Linux server, lm-srv01](4-linux-server.md)
5. [Start the ticketing system](5-ticketing-system.md)
6. [Create the company](6-create-the-company.md): users, groups, shared folders, printer, VPN and game

The [company information sheet](company-info.md) lists the staff, addresses and rules. You need it for the tickets.

## How the safety check works

Every script starts with the same check, called LabGuard. A script continues only when **all** of these are true:

- The computer is a virtual machine. A real PC reports its motherboard maker, so it fails here.
- The computer has the exact lab name, such as `LM-PC01`.
- A marker file exists that was made for this exact VM. A copy of the file does not work on another computer.
- The computer is in the lab domain, with the right job. (Windows only, and not for the first setup scripts, because the domain doesn't exist yet.)
- The script runs as administrator.

If a check fails, or can't be answered, the script says why and stops. There is no switch to skip the check. You can read it in [`LabGuard.psm1`](../scripts/guard/LabGuard.psm1) and [`lab-guard.sh`](../scripts/guard/lab-guard.sh).

Three habits keep your real PC safe:

1. **Look at the window title before you type.** It shows which VM you are in.
2. **Don't rename your real PC** to a lab name, and never copy the marker file to it.
3. **Don't share folders** from your real PC with the VMs. Scripts in a VM can't touch files they can't see.

The check protects you from the scripts in this repo. It can't protect you from commands you paste into the wrong window, so the guides say which machine every command is for.
