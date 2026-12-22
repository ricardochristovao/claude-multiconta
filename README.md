<p align="center">
  <img src="assets/banner.svg" alt="Clicking the yellow shortcut opens the Personal account, clicking the purple one opens Work" width="100%">
</p>

<h1 align="center">claude-multiconta</h1>

<p align="center">
  Use your personal and work Claude accounts at the same time, on the same computer.<br>
  Drop this project into Claude and it does the setup. You just sign in.
</p>

<p align="center">
  <a href="https://github.com/ricardochristovao/claude-multiconta/actions/workflows/tests.yml"><img alt="tests" src="https://github.com/ricardochristovao/claude-multiconta/actions/workflows/tests.yml/badge.svg"></a>
  <img alt="macOS" src="https://img.shields.io/badge/macOS-ready-555">
  <img alt="Windows beta" src="https://img.shields.io/badge/Windows-beta-2F6FED">
  <img alt="No dependencies" src="https://img.shields.io/badge/dependencies-none-2E9E5B">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-8247DB"></a>
</p>

<p align="center"><a href="README.pt-BR.md">🇧🇷 Leia em português</a></p>

The Claude desktop app keeps one account signed in at a time. If your company gives you a second account, you end up signing out and back in all day.

claude-multiconta gives each account its own shortcut, with the Claude icon in a color you pick. Click yellow for personal, purple for work. Both stay signed in and open.

## Quick start

1. Download the ZIP for your system: **[Mac](https://github.com/ricardochristovao/claude-multiconta/releases/latest/download/claude-multiconta-mac.zip)** or **[Windows (beta)](https://github.com/ricardochristovao/claude-multiconta/releases/latest/download/claude-multiconta-windows-beta.zip)**
2. Open the Claude desktop app, go to the **Code** tab (`</>`) and drag the ZIP into the chat.
3. Say what you want:

   > Set up two accounts with this project. The current one is Personal, in yellow. The new one is Work, in purple.

Claude checks your computer, creates the shortcuts and walks you through the one step it can't do: signing in.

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
| 💬 **Conversations that move** | Copy Code tab conversations to another account, with their history and files. The originals stay as they are. |
| 🧩 **Plugins to go** | Export the plugins of one account as ZIPs, ready to upload to the other. |
| 🟢 **Open at a glance** | The colored icon shows the running dot in the Dock while its account is open. |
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

Then quit and reopen the target account. Each copy has its own history, so the two never mix. Files that live inside the Claude app folder are copied too, using no extra disk space until you change them. Conversations about a project folder of yours keep using that folder.

This covers the **Code** tab only, since regular chats live in your online account. Check your company's rules before moving conversations between accounts.

## Take your plugins along

```bash
./multiconta.sh plugins export primary ~/Desktop/my-plugins
```

Then add the ZIPs under **Plugins** in the other account. Review a plugin before sharing it with a company account.

## Windows (beta)

The Windows version is new and has only been tested automatically, with a stand-in for the Claude app. If you try it, [tell us how it went](https://github.com/ricardochristovao/claude-multiconta/issues/new/choose).

Ask Claude the same way as on the Mac, or run it in PowerShell:

```powershell
cd skills\claude-multiconta\scripts\windows
powershell -ExecutionPolicy Bypass -File .\multiconta.ps1 doctor
powershell -ExecutionPolicy Bypass -File .\multiconta.ps1 test
powershell -ExecutionPolicy Bypass -File .\multiconta.ps1 create -Label Personal -Color yellow -Primary
powershell -ExecutionPolicy Bypass -File .\multiconta.ps1 create -Label Work -Color purple
```

Run `test` with your usual Claude open. If it fails, stop there: that version of Claude does not allow a second account this way.

Differences from the Mac version: icons are a colored tile with the first letter of the name, and copying conversations and exporting plugins are not available yet. Tools started by the second account (such as npm) keep their own caches.

## Good to know

- **The Dock also shows an orange icon** for each running window, because it is the same app. The colored icons take you to the right one, and quitting a colored icon quits only that account. A light theme in one account and a dark theme in the other helps too.
- **`~/.claude` is shared.** Claude Code skills, settings and history are the same in every account. If you need full separation, use another macOS user.
- **Connectors and account plugins** have to be added again in each account.
- **This relies on app internals.** The Mac version was tested on macOS 26.7 with Claude 19.39161. A Claude update could change things; `./multiconta.sh test` tells you if separate profiles still work.
- **Linux** is not supported yet. Pull requests are welcome.

Something off? See [troubleshooting](skills/claude-multiconta/references/troubleshooting.md).

## Undo

```bash
./multiconta.sh remove --label Work
```

This moves the shortcut to the Trash and keeps the account's data. Add `--with-profile` to move the data to the Trash as well.

## Contributing

Bug reports that include your system and Claude versions help the most (`doctor` prints them; remove any names you don't want to share). Run `bash tests/smoke.sh` before opening a pull request.

If this saved you from another sign-out, a ⭐ helps other people find it.

## Credits

The idea of opening Claude with a separate profile was documented by [Chad Timblin](https://chadtimbl.in/writings/claude-workflow-tips.html#multiple-accounts), building on [a post in r/ClaudeAI](https://redd.it/1rkdigx). The Windows sign-in lock workaround also comes from that guide. The code here was written from scratch.

Independent project, not affiliated with Anthropic. Claude is a trademark of Anthropic. [MIT license](LICENSE).
