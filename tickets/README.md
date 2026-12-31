# The 15 tickets

Each folder has a ticket from a confused user, a script that breaks the lab, and a solution.

You play **Alex Rowe**, the helpdesk technician. Keep the [company information sheet](../setup/company-info.md) open, like you would at work.

## How to work on a ticket

1. Start all three VMs. They should be in the state of your **company ready** snapshot.
2. Read the ticket and make a ticket for it in GLPI.
3. Run the break script.
4. Write down what you would ask the user. Then open the answers under "Ask first".
5. Look at the problem yourself, as the user sees it.
6. Find the cause. Use hints only when you are stuck.
7. Fix it, and test it as the user.
8. Write your reply to the user and close the ticket in GLPI.
9. Fill in a [write-up](../writeups/README.md).
10. Read the solution.

**Do one ticket at a time.** Two broken things at once are hard to tell apart.

**If you get lost,** shut down the VMs and restore the **company ready** snapshots. Restore LM-DC01 and LM-PC01 together.

## List

Start with an easy one. After that, the order is up to you.

| # | Ticket | From | Difficulty | Break script runs on |
|---|---|---|---|---|
| 01 | [cant log in!!!! meeting in 20 min](01-cant-log-in/ticket.md) | Grace Mbeki | Easy | LM-DC01 |
| 02 | [i moved to marketing but cant open the marketing stuff](02-new-team-no-files/ticket.md) | Ethan Brooks | Easy | LM-DC01 |
| 03 | [PRINTER](03-printer-does-nothing/ticket.md) | Chloe Fournier | Easy | LM-PC01 |
| 04 | [Moorhop wont start!! error MH-101](04-game-wants-anticheat/ticket.md) | FrogLord_99 | Easy | LM-PC01 |
| 05 | [internet half broken??](05-only-google-works/ticket.md) | Daniel Cho | Medium | LM-PC01 |
| 06 | [game just closes, NO error, want refund](06-game-closes-itself/ticket.md) | mimi.plays | Medium | LM-PC01 |
| 07 | [Intranet page is GONE](07-intranet-is-gone/ticket.md) | Amina Haddad | Medium | lm-srv01 |
| 08 | [my computer is dying](08-pc-is-so-slow/ticket.md) | Oscar Lindgren | Medium | LM-PC01 |
| 09 | [URGENT payroll!! S drive missing for everyone](09-finance-has-no-drive/ticket.md) | Robert Finch | Medium | LM-DC01 |
| 10 | [locked out AGAIN (3rd time today)](10-locked-out-again/ticket.md) | Carla Nunes | Hard | LM-PC01 |
| 11 | [stuck on connecting forever](11-game-stuck-connecting/ticket.md) | DadOfThree | Medium | LM-PC01 |
| 12 | [helpdesk website is dead so i send email](12-ticket-page-wont-open/ticket.md) | Yuki Tanaka | Medium | LM-DC01 |
| 13 | [server says permission denied](13-server-says-denied/ticket.md) | Omar Khalil | Hard | lm-srv01 |
| 14 | [i print and print and nothing comes](14-prints-never-arrive/ticket.md) | Ingrid Solberg | Medium | LM-PC01 |
| 15 | [VPN is green but nothing works](15-vpn-on-but-useless/ticket.md) | Elena Popescu | Hard | lm-srv01 |

Three tickets (04, 06 and 11) come from players whose game won't launch. The game is Moorhop, a tiny practice game in this repo. Real anti-cheats such as Riot Vanguard don't support virtual machines, so real games can't be used here. The solutions explain how the same steps work for real games.
