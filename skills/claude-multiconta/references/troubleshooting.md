# Troubleshooting

| Symptom | Likely cause | What to do |
|---|---|---|
| Sign-in opens the wrong account, or nothing happens | Two Claudes are open and the browser returns the sign-in to one of them | Close the sign-in tab, quit the other account with Cmd+Q and start over from the new account's shortcut |
| Copied conversations don't show up | The app reads the list when it opens, or the person is in the chat tab | Quit the target account with Cmd+Q, reopen it from the shortcut and go to the Code tab (`</>`) |
| Plugins screen is empty in the new account | It only lists what is installed in that account | Add them again there. Skills in `~/.claude/skills` work by typing `/` in the Code tab |
| Old icon in the Dock | Dock cache | Remove the shortcut from the Dock and drag it in again |
| Orange icons next to the colored ones in the Dock | The windows belong to the original app | Expected. Use the colored icons |
| A shortcut has no running dot | The account was opened some other way, or the shortcut is from an older version | Click the shortcut. If it is an old one, rebuild it with `multiconta.sh color --label <name> --color <color>` |
| The window doesn't come forward | macOS can keep the app you are typing in on top | Click the shortcut again |
| A shortcut stops working after a Claude update | The app may have changed | Run `multiconta.sh test`. If it fails, that version no longer accepts separate profiles |
| "already exists and was not created by this tool" | There is another `Claude-<name>` folder | Pick another name. Don't delete the folder |

## Start an account over

Quit the account and rename `~/Library/Application Support/Claude-<name>`. Don't delete it: it holds conversations and scheduled tasks. Remove the shortcut with `multiconta.sh remove --label <name>` and create it again.

## Undo

`multiconta.sh remove --label <name>` moves the shortcut to the Trash and keeps the data. With `--with-profile`, the account's folder goes to the Trash too: confirm with the person first. The primary account is never touched.
