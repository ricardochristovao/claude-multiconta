# Windows (beta)

Tell the person this version is a beta and has not been widely tested with the real app. The rules in `SKILL.md` still apply: never change the installed app or the primary account's data, never type passwords, and leave quitting Claude to the person.

Run commands with `powershell -ExecutionPolicy Bypass -File scripts\windows\multiconta.ps1 <command>`. If company policy blocks scripts, stop and say so; do not work around it.

1. `doctor` shows versions, install type and running instances.
2. Say that a window will open and close by itself. With the usual Claude open, run `test`. If it fails, stop, show the message and suggest opening an issue. Do not copy the app out of `WindowsApps`.
3. Create the shortcuts on the desktop:
   ```powershell
   multiconta.ps1 create -Label Personal -Color yellow -Primary
   multiconta.ps1 create -Label Work -Color purple
   ```
4. Give the person these steps: quit Claude completely, including from the tray near the clock; open the new account's shortcut and sign in; then open the other shortcut.
5. Confirm with `list`.

Data for each account lives in `%USERPROFILE%\.claude-multiconta\<name>`. The second account runs with its own `LOCALAPPDATA`, because recent Claude versions keep a single-instance lock there, so tools it starts (npm, MCP servers) have separate caches and settings.

Not available yet: copying conversations, exporting plugins, adopting a profile made by hand.

`remove -Label <name>` deletes the shortcut and keeps the data. With `-WithProfile`, the data goes to the Recycle Bin: confirm with the person first.
