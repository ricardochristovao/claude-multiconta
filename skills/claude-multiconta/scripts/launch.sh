#!/bin/bash
# Runs inside each shortcut. Prints one line:
#   running:PID     account already open (the shortcut just raises its window)
#   login-conflict  first sign-in while another Claude is open
#   started:PID | failed | closed (only with --status)
here="$(cd "$(dirname "$0")" && pwd)"
APP="$(sed -n 1p "$here/multiconta.conf")"
PROFILE="$(sed -n 2p "$here/multiconta.conf")"   # empty = primary account
export BIN="$APP/Contents/MacOS/Claude" PROFILE

# Main processes only. The match is exact: "Claude-Work" never matches "Claude-Work2".
mains() { ps -axww -o pid=,command= | awk '{p=$1; sub(/^ *[0-9]+ /,""); if (index($0,ENVIRON["BIN"])==1 && !index($0,"--type=")) print p "\t" $0}'; }
mine() {
  mains | awk -F'\t' '{
    if (ENVIRON["PROFILE"]=="") { if (!index($2,"--user-data-dir")) {print $1; exit} }
    else { w=ENVIRON["BIN"] " --user-data-dir=" ENVIRON["PROFILE"]
           if ($2==w || index($2,w " --")==1) {print $1; exit} } }'
}

pid="$(mine)"
[ -n "$pid" ] && { echo "running:$pid"; exit 0; }
[ "${1:-}" = "--status" ] && { echo "closed"; exit 0; }

if [ -n "$PROFILE" ] && [ "${1:-}" != "--force" ]; then
  logged="$(find "$PROFILE/claude-code-sessions" -mindepth 2 -maxdepth 2 -type d 2>/dev/null | head -n1)"
  [ -z "$logged" ] && [ -n "$(mains)" ] && { echo "login-conflict"; exit 0; }
fi

if [ -n "$PROFILE" ]; then open -n -a "$APP" --args --user-data-dir="$PROFILE"; else open -n -a "$APP"; fi
for _ in $(seq 40); do pid="$(mine)"; [ -n "$pid" ] && { echo "started:$pid"; exit 0; }; sleep 0.25; done
echo failed
