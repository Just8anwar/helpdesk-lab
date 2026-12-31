# 4. Build the Linux server, lm-srv01

Many companies run Windows PCs and Linux servers together. This one runs the ticketing system, the company web page and the VPN. It has no desktop, only a command line, and you will control it from the Windows PC like a real admin does.

## Create the VM

| Setting | Value |
|---|---|
| Name | `lm-srv01` |
| ISO image | The Ubuntu Server 26.04 file |
| Unattended installation | **Off** (untick it) |
| Memory | 4096 MB |
| Processors | 2 |
| Disk | 40 GB |

In **Settings > Network**, choose **NAT Network** and **LarkmoorNet**.

## Install Ubuntu Server

Move with the arrow keys and Tab. Press Enter to select. Keep the defaults except here:

**Network connections.** Select the adapter (often `enp0s3`), then **Edit IPv4 > Manual**:

| Setting | Value |
|---|---|
| Subnet | `10.20.30.0/24` |
| Address | `10.20.30.20` |
| Gateway | `10.20.30.1` |
| Name servers | `10.20.30.10` |
| Search domains | `corp.larkmoor.test` |

**Profile.**

| Setting | Value |
|---|---|
| Your server's name | `lm-srv01` |
| Username | `labadmin` |
| Password | A new one, saved in your password manager |

**SSH.** Tick **Install OpenSSH server**.

**Featured server snaps.** Select nothing. Docker comes later from Ubuntu's own packages.

When it finishes, choose **Reboot now**. If it asks you to remove the installation disc, press Enter.

## Connect from the Windows PC

SSH lets you control another computer by typing commands. **In LM-PC01**, open PowerShell and run:

```powershell
ssh labadmin@10.20.30.20
```

Type `yes` the first time, then the password. Nothing appears while you type a password, which is normal. Your prompt should now start with `labadmin@lm-srv01`.

## Download this repo and register the machine

**In that SSH window** (lm-srv01):

```bash
hostname
sudo apt update && sudo apt upgrade -y
sudo apt install -y git
git clone https://github.com/Just8anwar/helpdesk-lab.git ~/helpdesk-lab
cd ~/helpdesk-lab
sudo bash scripts/setup/register-lab-machine.sh
```

`hostname` must show `lm-srv01`. Your Fedora or Windows PC would show a different name.

## Check your work

```bash
ip -brief address
ping -c 3 10.20.30.10
resolvectl query lm-dc01.corp.larkmoor.test
```

You should see your address `10.20.30.20`, three replies, and the address of LM-DC01.

If the ping gets no reply but `resolvectl` works, that's fine. The Windows firewall can block ping.

Take a snapshot called **clean server**.

Next: [start the ticketing system](5-ticketing-system.md)
