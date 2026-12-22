<p align="center">
  <img src="assets/banner.svg" alt="Two Claude desktop accounts open side by side on one Mac, each with its own color" width="100%">
</p>

<h1 align="center">claude-multiconta</h1>

<p align="center">
  Use your personal and work Claude accounts at the same time, on the same Mac.<br>
  Drop this project into Claude and it does the setup. You just sign in.
</p>

<p align="center">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-only-555">
  <img alt="No dependencies" src="https://img.shields.io/badge/dependencies-none-2E9E5B">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-8247DB"></a>
</p>

<p align="center"><a href="README.pt-BR.md">🇧🇷 Leia em português</a></p>

The Claude desktop app keeps one account signed in at a time. If your company gives you a second account, you end up signing out and back in all day.

claude-multiconta gives each account its own shortcut, with the Claude icon in a color you pick. Click yellow for personal, purple for work. Both stay signed in and open.

## Quick start

1. **[Download the ZIP](https://github.com/ricardochristovao/claude-multiconta/archive/refs/heads/main.zip)**
2. Open the Claude desktop app, go to the **Code** tab (`</>`) and drag the ZIP into the chat.
3. Say what you want:

   > Set up two accounts with this project. The current one is Personal, in yellow. The new one is Work, in purple.

Claude checks your Mac, creates the shortcuts and walks you through the one step it can't do: signing in.

<details>
<summary><b>Prefer the plugin or the terminal?</b></summary>

**As a Claude Code plugin**

```
/plugin marketplace add ricardochristovao/claude-multiconta
/plugin install claude-multiconta@claude-multiconta
```

**From the terminal**

```bash
git clone https://github.com/ricardochristovao/claude-multiconta.git
cd claude-multiconta/skills/claude-multiconta/scripts
./multiconta.sh doctor
./multiconta.sh test
./multiconta.sh create --label Personal --color yellow --primary
./multiconta.sh create --label Work --color purple
```

`--primary` is for the account you are already signed in to. Quit Claude before the first sign-in on the new shortcut.

Colors: `purple` `yellow` `blue` `green` `pink` `red` `cyan` `graphite`, or any hex code like `#FF8800`.

</details>

## What you get

| | |
|---|---|
| 🔐 **Separate sign-ins** | Each account has its own data folder. No more signing out to switch. |
| 🎯 **The right window** | If the account is already open, its shortcut raises that window and never opens a duplicate. |
| 🚦 **A sign-in guard** | With two Claudes open, a first sign-in can land in the wrong account. The shortcut warns you before that happens. |
| 💬 **Conversations that move** | Copy Code tab conversations to another account. The originals stay as they are. |
| 🎨 **Your colors** | Icons are generated on your Mac from the Claude app you already have. |
| ↩️ **Easy undo** | Shortcuts go to the Trash and your data stays. |

## How it works

The Claude app can start with a separate data folder. Each shortcut is a small Mac app that opens your installed Claude with the folder for that account, or finds the window if it is already running.

```
Claude Personal.app ─┐                        ┌─ your current data (untouched)
                     ├─► /Applications/Claude ─┤
Claude Work.app ─────┘     (never modified)    └─ Claude-Work/
```

Because every shortcut opens the same app, one Claude update covers all accounts. It is all Bash and AppleScript, short enough to read before you run it: [`scripts/`](skills/claude-multiconta/scripts).

## Copy conversations between accounts

Ask Claude: *"Copy my work conversations to the Work account."* Or do it yourself:

```bash
./multiconta.sh chats list primary
./multiconta.sh chats copy primary Work a1b2c3d4            # preview
./multiconta.sh chats copy primary Work --apply a1b2c3d4    # copy
```

Then quit and reopen the target account. This covers the **Code** tab only, since regular chats live in your online account. Keep the originals: both copies use the same files on disk. Check your company's rules before moving conversations between accounts.

## Good to know

- **The Dock still shows the orange icon** for running windows, because it is the same app. The colored shortcuts take you to the right one. A light theme in one account and a dark theme in the other helps too.
- **`~/.claude` is shared.** Claude Code skills, settings and history are the same in every account. If you need full separation, use another macOS user.
- **Connectors and account plugins** have to be added again in each account.
- **This relies on app internals.** Tested on macOS 26.7 with Claude 19.39161. A Claude update could change things; `./multiconta.sh test` tells you if separate profiles still work.
- **Windows and Linux** are not supported yet. Pull requests are welcome.

Something off? See [troubleshooting](skills/claude-multiconta/references/troubleshooting.md).

## Undo

```bash
./multiconta.sh remove --label Work
```

This moves the shortcut to the Trash and keeps the account's data. Add `--with-profile` to move the data to the Trash as well.

## Contributing

Bug reports that include your macOS and Claude versions help the most (`./multiconta.sh doctor` prints them; remove any names you don't want to share). Run `bash tests/smoke.sh` before opening a pull request.

If this saved you from another sign-out, a ⭐ helps other people find it.

## Credits

The idea of opening Claude with a separate profile was documented by [Chad Timblin](https://chadtimbl.in/writings/claude-workflow-tips.html#multiple-accounts), building on [a post in r/ClaudeAI](https://redd.it/1rkdigx). The code here was written from scratch.

Independent project, not affiliated with Anthropic. Claude is a trademark of Anthropic. [MIT license](LICENSE).
