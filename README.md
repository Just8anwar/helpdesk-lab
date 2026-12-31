# Helpdesk practice lab

A small fake company that runs in virtual machines on one PC. It comes with 15 broken-on-purpose support tickets to practise on.

The company is **Larkmoor Games**, a made-up game studio with 30 staff. The lab has a Windows Server with Active Directory, a Windows 11 PC, an Ubuntu server and a ticketing system. All the software is free to use for practice.

## What is AI-made and what is mine

- **The kit was built with AI help.** Claude, an AI assistant, wrote the setup guide, scripts, tickets, solutions, template and interview questions.
- **The write-ups are mine.** Everything I put in [`writeups/`](writeups/) is my own work on a ticket. If a ticket has no write-up there, I have not solved it.

## Safety

Every script checks that it is running on the right lab machine before it does anything. On any other computer, it stops and changes nothing. See [how the safety check works](setup/README.md#how-the-safety-check-works).

## What was tested

The scripts ran on throwaway Windows Server 2025 and Ubuntu machines. **Nobody has built the complete lab from this guide yet, and the Active Directory scripts never ran against a real domain.** [TESTING.md](TESTING.md) has the full list.

## Start here

1. [Set up the lab](setup/README.md)
2. [Create the fake company](setup/6-create-the-company.md)
3. [Work on the 15 tickets](tickets/README.md)
4. [Write up what you did](writeups/README.md)
5. [Practise 40 interview questions](interview/README.md)

## Licence

[MIT](LICENSE).
