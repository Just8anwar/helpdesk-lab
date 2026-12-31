# 1. Install VirtualBox and create the network

You do this step on your **real PC**. It is the only step that changes anything there: it installs VirtualBox and adds one virtual network.

**Use Windows 11 as the host.** VirtualBox also exists for Linux, but a user on the VirtualBox forum reported in December 2026 that it did not work properly on Fedora 45. The rest of this guide is the same either way.

## Install VirtualBox

1. Open [virtualbox.org/wiki/Downloads](https://www.virtualbox.org/wiki/Downloads) and download the package for Windows hosts.
2. Run the installer and keep the default options. Your internet drops for a few seconds while it adds its network driver.
3. Start VirtualBox.

If VirtualBox says that virtualization is off, turn on **SVM Mode** in your BIOS. On an AM5 board it is in the CPU settings.

## Create the lab network

The three VMs need a private network where they can see each other and reach the internet.

1. In VirtualBox, open the **Network** tool. In some versions it is under **File > Tools > Network Manager**.
2. Open the **NAT Networks** tab and select **Create**.
3. Fill it in like this and select **Apply**:

| Setting | Value |
|---|---|
| Name | `LarkmoorNet` |
| IPv4 Prefix | `10.20.30.0/24` |
| Enable DHCP | **Off** |
| Enable IPv6 | Off |

DHCP is off because `LM-DC01` will hand out addresses, like a real office server does. Two DHCP servers on one network cause random problems.

You can also do it with one command in PowerShell on your real PC:

```powershell
& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" natnetwork add --netname LarkmoorNet --network "10.20.30.0/24" --enable --dhcp off
```

## Know these before you go on

- **Snapshots are your undo button.** In VirtualBox, a snapshot saves a VM exactly as it is now, and you can go back to it in a minute. The guides tell you when to take one.
- **The host key** releases your mouse and keyboard from a VM. By default it is the **right Ctrl** key.
- **A green turtle** in the VM's status bar means Windows' own Hyper-V is running underneath, and VMs are slower. They still work. Don't turn off Secure Boot, TPM or Memory Integrity to get rid of it, because those protect your PC and some anti-cheats need them.
- **Shut down the VMs before you play.** They use half your memory. Never install Valorant inside a VM either: Riot says its anti-cheat [doesn't support virtual machines](https://support.riotgames.com/en-us/riot/client/error-van-9100).

Next: [build the domain controller](2-domain-controller.md)
