# 40 helpdesk interview questions

Short answers in simple words. Cover the answer, say yours out loud, then compare.

**Don't learn them by heart.** Interviewers notice it. Learn the idea, then use your own words and an example from your own practice tickets.

> The answers about your own experience are only examples. Say only what is true for you. In a lab, you *practised* Active Directory. You didn't *work* with it in a company, and it's fine to say that.

## About you

<details>
<summary><b>1. Tell me about yourself.</b></summary>

Keep it under a minute: what you do now, what you've done that fits this job, and why you want it. *Example: "I study computer science and I've tuned and fixed gaming PCs for other people. I built a practice company network at home to learn Active Directory and tickets. I want to do this work every day."* Use only things that are true for you.

</details>

<details>
<summary><b>2. You have no helpdesk job on your CV. Why should we hire you?</b></summary>

Say it openly, then show proof. "That's right, this would be my first helpdesk job. I practised with a home lab, and I can show you a write-up of a ticket I solved." Then tell the story of one ticket.

</details>

<details>
<summary><b>3. Why do you want to work on a helpdesk?</b></summary>

Give a real reason: you like finding out why something broke, and you like it when a person can work again. Don't say that it's only a step to something better.

</details>

<details>
<summary><b>4. How do you work well from home?</b></summary>

Talk about habits: fixed hours, a quiet place, quick replies in chat, and good notes in the ticket. Say early when you're stuck, because nobody can see it.

</details>

<details>
<summary><b>5. Tell me about a problem that you couldn't solve at first.</b></summary>

Pick a true one. Say what you tried, what didn't work, who or what helped, and what you do differently now.

</details>

## Working with users

<details>
<summary><b>6. A user is angry and shouts. What do you do?</b></summary>

Stay calm and let them finish. Say that you understand why it's annoying, then say what you'll do first. Don't argue, and don't take it personally.

</details>

<details>
<summary><b>7. How do you explain something technical to a person who isn't technical?</b></summary>

Use short sentences and things they know. Tell them what to do, not how it works. Example for DNS: "It's the phone book of the network."

</details>

<details>
<summary><b>8. A user says: "It doesn't work." What do you ask?</b></summary>

What did you want to do? What did you see, word for word? When did it start? What changed? Does it happen to other people?

</details>

<details>
<summary><b>9. Two tickets come in: the director's mouse is broken, and a whole team can't open their files. Which one is first?</b></summary>

The team, because more people can't work. Tell the director when you'll help, or have somebody bring a spare mouse.

</details>

<details>
<summary><b>10. What do you do when you don't know the answer?</b></summary>

Say so, and say what happens next. "I don't know yet. I'll check and come back to you before 3." Then search the knowledge base and old tickets, and ask a colleague.

</details>

<details>
<summary><b>11. When do you pass a ticket to the next level (escalate)?</b></summary>

When you don't have the rights, when the time limit is close, when it affects many people, or when it looks like a security problem. Write down what you already tried, so nobody has to ask the user again.

</details>

<details>
<summary><b>12. What goes into a good ticket note?</b></summary>

The problem, what you checked, what you found, what you did, and what's still open. A colleague should be able to continue without calling you.

</details>

<details>
<summary><b>13. What is an SLA?</b></summary>

A service level agreement. It's a promise about time, such as "we answer urgent tickets within 1 hour".

</details>

<details>
<summary><b>14. What's the difference between an incident and a request?</b></summary>

An incident means that something is broken. A request means that somebody wants something new, such as access or software.

</details>

## Accounts and Active Directory

<details>
<summary><b>15. What is Active Directory?</b></summary>

The central list of users, computers and groups in a Windows company network. It checks who you are when you sign in, and what you may open.

</details>

<details>
<summary><b>16. What is a domain controller?</b></summary>

The server that runs Active Directory. If it's down, people have trouble signing in and opening shared folders.

</details>

<details>
<summary><b>17. A user is locked out. What do you do?</b></summary>

Check who they are, unlock the account, and ask why it happened. If it locks again, search for a device or program that still uses an old password.

</details>

<details>
<summary><b>18. How do you reset a password safely?</b></summary>

Check the person's identity by the company's rules first. Set a temporary password, tick "must change at next sign-in", and never send it in the same message as the username.

</details>

<details>
<summary><b>19. What's the difference between a locked, a disabled and an expired account?</b></summary>

**Locked:** too many wrong passwords. **Disabled:** an administrator turned it off, for example when somebody left. **Expired:** it had an end date, which is common for temporary staff. Ask before you enable a disabled account.

</details>

<details>
<summary><b>20. What is a group, and why not give rights to each person?</b></summary>

A group is a list of people with the same access. You change one list and not 50 folders, and you can see at a glance who has access.

</details>

<details>
<summary><b>21. What is Group Policy?</b></summary>

Rules that Active Directory sends to PCs and users, such as password length or a screen lock. `gpupdate /force` loads them now, and `gpresult /r` shows which ones arrived.

</details>

<details>
<summary><b>22. A user can't open a shared folder. What do you check?</b></summary>

Can others open it? Is the person in the right group? Did they sign out and in after the change? Does the owner of the folder agree?

</details>

<details>
<summary><b>23. What is multi-factor authentication (MFA)?</b></summary>

Two different proofs that it's you, such as a password and a code on your phone. If a password is stolen, the thief still can't get in.

</details>

## Network

<details>
<summary><b>24. What is an IP address?</b></summary>

The number of a device on a network, so others can reach it. Example: `10.20.30.10`.

</details>

<details>
<summary><b>25. What is DNS?</b></summary>

It turns names into addresses. If DNS fails, `ping 1.1.1.1` works but websites don't open by name.

</details>

<details>
<summary><b>26. What is DHCP?</b></summary>

It gives each device an IP address automatically, with the DNS server and the way to the internet.

</details>

<details>
<summary><b>27. A PC has an address that starts with 169.254. What does that mean?</b></summary>

The PC got no answer from DHCP and made up its own address. Check the cable or Wi-Fi, then the DHCP server. After that, try `ipconfig /renew`.

</details>

<details>
<summary><b>28. A user has no internet. What are your first steps?</b></summary>

Ask if others have it too. Check the cable or Wi-Fi. Look at `ipconfig /all`. Ping the gateway, then `1.1.1.1`, then a name. The first one that fails shows you where the problem is.

</details>

<details>
<summary><b>29. What is a VPN?</b></summary>

A protected tunnel over the internet to the company network. People use it to reach company systems from home.

</details>

<details>
<summary><b>30. The VPN says "connected", but the user can't open anything. What do you check?</b></summary>

Does internal DNS work? Can you reach a server by its number? Did the user get the right address? Does data come back, or does it only go out?

</details>

## Windows, printers and Linux

<details>
<summary><b>31. A PC is very slow. How do you start?</b></summary>

Open Task Manager and see what's busy: processor, memory, disk or network. Then find the program that causes it. Ask when it started and what changed.

</details>

<details>
<summary><b>32. A user can't print. What do you check?</b></summary>

Can others print on it? Is it the right printer? Is something stuck in the queue? Is the Print Spooler service running? Does the PC send to the right address?

</details>

<details>
<summary><b>33. What is Event Viewer for?</b></summary>

It shows what Windows and programs wrote down, such as crashes, failed services and lockouts. Look at the time the problem happened.

</details>

<details>
<summary><b>34. What is a Windows service?</b></summary>

A program that runs in the background without a window, such as the Print Spooler. You manage services in `services.msc`.

</details>

<details>
<summary><b>35. A PC doesn't start any more after an update. What do you do?</b></summary>

Ask what's on the screen. Try the recovery menu: Startup Repair, then uninstall the last update, then Safe Mode. Make sure that the user's files are safe before anything bigger.

</details>

<details>
<summary><b>36. How do you connect to a Linux server, and how do you check a service?</b></summary>

Connect with `ssh user@server`. Check with `systemctl status name`, and read the messages with `journalctl -u name`.

</details>

<details>
<summary><b>37. A game or program doesn't start and shows no error. What do you do?</b></summary>

Look for its log file and check Event Viewer. Ask what changed. Then try the small fixes first: restart, rename the settings, verify the files, and look at the antivirus. Reinstall last.

</details>

## Security

<details>
<summary><b>38. A user clicked a link in a strange email and typed their password. What do you do?</b></summary>

Act fast and stay kind. Report it to the security team right away. Change the password, sign the account out everywhere, and check MFA. Thank the user for telling you, so they do it again next time.

</details>

<details>
<summary><b>39. Somebody calls, says they are the director, and needs a new password now. What do you do?</b></summary>

Follow the same check as for everybody, such as a call back on the number in the directory. Pressure and hurry are typical for an attack. A real director will understand.

</details>

<details>
<summary><b>40. What does "least privilege" mean?</b></summary>

People get only the access they need for their work. Then a mistake or a stolen password does less damage. It's also why you shouldn't use an administrator account for daily work.

</details>

## Questions you can ask them

These don't count towards the 40. Pick two:

- What does a normal day look like for the first month?
- Which tickets come in most often?
- Which ticketing system and remote tools do you use?
- Who can I ask when I'm stuck?
- What would make you say after three months that I'm doing well?
