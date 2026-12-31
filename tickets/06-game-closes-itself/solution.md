# Solution 06

This gives the answer away. Try [the ticket](ticket.md) first.

**Topic:** a game that doesn't launch · **Fix on:** LM-PC01

## Cause

The settings file has an impossible screen size (99999 x 0). The game can't make a window like that, so it closes without a message.

## How to find it

1. Nothing on the screen, so read the log as the same user: `%LOCALAPPDATA%\Moorhop\moorhop.log`. The last line says:

   `FATAL: cannot create a window of 99999 x 0 from C:\ProgramData\Larkmoor Games\Moorhop\settings.ini`

2. Open that file. The width and height make no sense.
3. The user changed the settings just before it broke, so the story fits.

## Fix

Rename the file, so the game makes a new one with normal values:

```powershell
Rename-Item 'C:\ProgramData\Larkmoor Games\Moorhop\settings.ini' 'settings-old.ini'
```

Renaming is better than deleting. You can still look at the old file, and undo it.

## Check

The game starts, and there is a new `settings.ini`.

## Your reply should say

- Sorry for the trouble, and that this can be fixed in a minute without a refund.
- Three short steps: open the folder, rename the file, start the game.
- Why reinstalling didn't help: a reinstall replaces the program, but keeps personal settings on purpose.

## The same problem in real games

Most games keep settings outside the game folder, often in `%LOCALAPPDATA%`, `%APPDATA%` or Documents. "Verify files" and a reinstall don't touch them. So when a game crashes at the start, and it began after a change of settings or monitor, rename its settings folder before you do anything bigger.

If the log is no help, look in **Event Viewer > Windows Logs > Application** for an "Application Error" with the name of the game.
