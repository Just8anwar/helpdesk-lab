# Company information sheet

This is what a helpdesk technician at Larkmoor Games can look up. Keep it open while you work on tickets.

## People

| Department | Staff (the manager is first) |
|---|---|
| Management | Helena Brandt (CEO), Victor Osei (COO) |
| Human Resources | Amina Haddad, Lucas Meyer, Chloe Fournier (also front desk) |
| Finance | Robert Finch, Ingrid Solberg, Tomasz Zielinski, Grace Mbeki |
| Marketing | Sofia Marino, Daniel Cho, Leila Benali, Oscar Lindgren, Nina Petrova |
| Player Support | Marcus Webb, Yuki Tanaka, Fatima Idrissi, Jonas Keller, Carla Nunes, Ethan Brooks |
| Development | Priya Nair, Omar Khalil, Elena Popescu, Ben Carter, Mei Lin, Andre Silva |
| IT | Karim Mansour, Julia Novak (servers), Noah Fischer (network), Alex Rowe (helpdesk: **you**) |

Usernames are `firstname.lastname`. The phone number, employee ID and manager of each person are in Active Directory.

## Machines and addresses

| Name | Address | Job |
|---|---|---|
| `LM-DC01` | `10.20.30.10` | Users, DNS, DHCP, shared folders |
| `LM-PC01` | Automatic (`10.20.30.100` to `200`) | Office PC |
| `lm-srv01` | `10.20.30.20` | Web pages, printer, VPN |
| Internet gateway | `10.20.30.1` | |

## Services

| Service | Where | Address it must have |
|---|---|---|
| Intranet | `http://intranet.corp.larkmoor.test` | `10.20.30.20` |
| Ticketing system | `http://tickets.corp.larkmoor.test:8080` | `10.20.30.20` |
| Time sheets (VPN only) | `http://timesheets.corp.larkmoor.test` | `10.99.0.1` |
| Moorhop update server | `play.corp.larkmoor.test` | `10.20.30.20` |
| Front Desk Printer | Network printer, port 9100 | `10.20.30.20` |
| VPN | WireGuard on lm-srv01, UDP port 51820 | Elena's PC gets `10.99.0.2` |

## Shared folders

| Folder | Drive | Who can open it |
|---|---|---|
| `\\LM-DC01\Company` | P: | Everyone can read, HR can change |
| `\\LM-DC01\<department>` | S: | Only that department, through the group `GG-<department>` |

The files are in `C:\Shares` on LM-DC01. Share permission: *Authenticated Users* can change. NTFS permissions then decide who really gets in.

## Rules

- **Accounts lock** after 5 wrong passwords. They unlock by themselves after 30 minutes.
- **Passwords** have 12 characters or more.
- **Check who is calling** before you reset a password or unlock an account. Compare the employee ID, or call back on the number in AD.
- **Access to a folder** needs a yes from the manager of that department.
- **Finance** can't use USB sticks. This is on purpose.
- **Never ask a user for their password.**

## Moorhop, the company game

| Thing | Where |
|---|---|
| Program | `C:\Program Files\Larkmoor Games\Moorhop` |
| Settings | `C:\ProgramData\Larkmoor Games\Moorhop\settings.ini` |
| Log | `%LOCALAPPDATA%\Moorhop\moorhop.log` |
| Anti-cheat | Windows service `MoorGuard`, starts automatically |
