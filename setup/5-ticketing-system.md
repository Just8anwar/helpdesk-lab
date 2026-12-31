# 5. Start the ticketing system

Helpdesk work lives in a ticketing system. Every problem gets a ticket with a number, a status and notes, so nothing gets lost and a colleague can continue your work.

This lab uses **GLPI**, which is free and open source. It runs in Docker, a tool that runs an app with everything it needs in a closed box (a "container").

## Install it

**In lm-srv01** (over SSH from LM-PC01):

```bash
cd ~/helpdesk-lab
sudo bash setup/glpi/install-glpi.sh
```

The script installs Docker, makes a random database password, and starts GLPI. The first start can take a few minutes. To see if both containers are running:

```bash
sudo docker compose --project-directory /opt/glpi ps
```

## First sign-in

1. **In LM-PC01**, open Edge and go to `http://10.20.30.20:8080`.
2. Sign in with user `glpi` and password `glpi`.
3. GLPI shows a warning about default passwords. Change the passwords of all four default accounts: `glpi`, `tech`, `normal` and `post-only` (its password is `postonly`).

If the page doesn't load yet, wait two minutes. Then look at what it says it is doing:

```bash
sudo docker compose --project-directory /opt/glpi logs --tail 30 glpi
```

> The page uses `http`, so the connection isn't encrypted. That's fine inside this closed lab. A real company must use `https`.

## Learn the four things you need

Sign in as `tech`, then try each one:

1. **Create a ticket:** *Assistance > Create ticket*. Give it a short title and paste the user's message in the description.
2. **Set urgency and category.** Urgency is how fast it's needed. Impact is how many people it hurts. GLPI uses both to work out the priority.
3. **Add a follow-up.** This is a message on the ticket. A **private** follow-up is a note that only technicians see.
4. **Add a solution.** This closes the work and tells the user what you did.

For each practice ticket, make a ticket in GLPI first and work in it like you would at a job. The menu names can be a little different in your version.

Take a snapshot of lm-srv01 called **ticketing works**.

You now have a working office with nobody in it.

Next: [create the company](6-create-the-company.md)
