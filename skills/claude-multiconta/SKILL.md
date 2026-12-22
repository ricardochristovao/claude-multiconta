---
name: claude-multiconta
description: Sets up several Claude desktop accounts on one computer (macOS, Windows in beta), open at the same time, each with its own sign-in, shortcut and icon color, and copies Code tab conversations between them. Use when the person wants two Claude accounts (personal and work), to switch accounts without signing out, to keep a client or company account apart, to move conversations between accounts, or when a second account's sign-in lands in the wrong window. Também para "duas contas do Claude", "conta pessoal e do trabalho", "multi conta".
---

# Several Claude accounts on one computer

On Windows, read `references/windows.md` and follow it instead of the steps below.

Always use `scripts/multiconta.sh` (in this folder) instead of redoing the steps by hand. Reply in the person's language, without jargon.

## Rules

- Never copy, rename or change `/Applications/Claude.app`. Every shortcut opens that same app.
- Never write to the primary account's folder, `~/Library/Application Support/Claude`.
- Never type passwords or complete a sign-in for the person.
- This session may be running inside the primary Claude: quitting it interrupts the conversation. Leave that step to the person and give the instructions first.
- On Linux, say it is not supported and stop.

## Set up

1. Run `multiconta.sh doctor`. If a sandbox blocks `~/Library` or `/Applications`, ask the person to run Claude Code without the sandbox.
2. Find out the name and color of each account. If the person didn't say, propose and go on: current account in yellow, new one in purple.
3. Say that a window will open and close by itself, then run `multiconta.sh test`. If it fails, stop: this app version does not accept separate profiles.
4. Create the shortcuts:
   ```bash
   multiconta.sh create --label Personal --color yellow --primary
   multiconta.sh create --label Work --color purple
   ```
   Use `--primary` only for the account already signed in. Repeat the second command for more accounts. If the person already has a separate profile made by hand in `~/Library/Application Support/Claude-<name>`, use the same name and add `--adopt`.
5. Show the shortcuts with `open -R "<shortcut path>"`.
6. Give the person these steps and wait:
   1. Drag the shortcuts to the Dock.
   2. Quit Claude with Cmd+Q. With two open, the sign-in can land in the wrong window.
   3. Open the new account's shortcut and sign in.
   4. Open the previous account's shortcut. It is still signed in.
7. When the person is back, confirm with `multiconta.sh list`.

Also tell them, briefly:

- While an account is open, its colored icon shows the running dot. The Dock also shows an orange icon for each window; the colored ones lead to the right account, and quitting a colored icon quits that account.
- A different theme in each account (light and dark) helps tell them apart.
- `~/.claude` skills, settings and Claude Code history are shared by all accounts. Full separation needs another macOS user.

## Copy Code tab conversations

Regular chats live in the online account and cannot be copied. Code tab conversations can. This is an internal app format with no official support: say so.

1. The target account must have signed in already.
2. `multiconta.sh chats list primary` shows id, date, state, title and folder.
3. Pick what the person asked for. Titles mislead: when in doubt, ask. Continuing a conversation sends its content through the other account, so leave out anything personal, from another client or containing passwords, and say what was left out.
4. Run `multiconta.sh chats copy primary Work ID...` (preview), then again with `--apply`.
5. Ask the person to quit the target account with Cmd+Q, reopen it from the shortcut and look in the Code tab (`</>`), not the chat tab.
6. Explain what was copied: each copy has its own history. Files inside the Claude app folder were copied to `multiconta-files` in the new account, so the original can be deleted later. Project folders of the person are not duplicated: both conversations use the same one. Older messages may still mention the original path; the files are in the current folder.

## Plugins and connectors

- Skills in `~/.claude/skills` already work in the Code tab of every account.
- Account plugins: `multiconta.sh plugins export primary <folder>` creates one ZIP per plugin. Check them for secrets, then the person uploads them under Plugins in the other account.
- Connectors are per account and the person connects them again. Connector addresses may contain tokens: never show them.

## Problems

Read `references/troubleshooting.md` when something doesn't go as expected.
