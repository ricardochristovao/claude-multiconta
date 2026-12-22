#!/bin/bash
# claude-multiconta: one Claude desktop instance per account, on the same Mac.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="${MULTICONTA_APP:-/Applications/Claude.app}"
SUPPORT="${MULTICONTA_SUPPORT:-$HOME/Library/Application Support}"
MARK="multiconta-profile"
if [ -n "${MULTICONTA_DEST:-}" ]; then DEST="$MULTICONTA_DEST"
elif [ -w /Applications ]; then DEST=/Applications
else DEST="$HOME/Applications"; fi

die() { echo "ERROR: $*" >&2; exit 1; }
usage() { cat <<'U'
Usage:
  multiconta.sh doctor                                  check this Mac, change nothing
  multiconta.sh test                                    open and close a throwaway profile
  multiconta.sh create --label NAME --color COLOR [--primary | --adopt]
  multiconta.sh color --label NAME --color COLOR        recolor and rebuild the shortcut
  multiconta.sh list
  multiconta.sh chats list NAME|primary
  multiconta.sh chats copy SOURCE TARGET [--apply] ID...
  multiconta.sh plugins export NAME|primary FOLDER      zip the plugins of an account
  multiconta.sh remove --label NAME [--with-profile]    move to the Trash
Colors: purple yellow blue green pink red cyan graphite or #RRGGBB
U
}
hex() { case "$1" in
  roxo|purple) echo '#8247DB';; amarelo|yellow) echo '#F2B521';; azul|blue) echo '#2F6FED';; verde|green) echo '#2E9E5B';;
  rosa|pink) echo '#E0529C';; vermelho|red) echo '#D43A3A';; ciano|cyan) echo '#1AA5B8';; grafite|graphite) echo '#4A4F5A';;
  *) [[ "$1" =~ ^#[0-9A-Fa-f]{6}$ ]] || die "invalid color: $1"; echo "$1";; esac; }
check_label() { [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9\ _-]{0,29}$ ]] || die "names take unaccented letters, digits, spaces, - and _ (up to 30)"; }
slug() { echo "${1// /-}"; }
plist() { /usr/libexec/PlistBuddy -c "Print :$2" "$1/Contents/Info.plist" 2>/dev/null || true; }
ours() { [ -d "$1" ] && [ -n "$(plist "$1" MulticontaLabel)" ]; }
# PID<TAB>profile (empty = primary)
mains() { BIN="$APP/Contents/MacOS/Claude" ps -axww -o pid=,command= | BIN="$APP/Contents/MacOS/Claude" awk '{p=$1; sub(/^ *[0-9]+ /,""); b=ENVIRON["BIN"]; if (index($0,b)==1 && !index($0,"--type=")) {i=index($0,"--user-data-dir="); print p "\t" (i ? substr($0,i+16) : "")}}'; }
pid_of() { mains | P="$1" awk -F'\t' '$2==ENVIRON["P"] || (ENVIRON["P"]!="" && index($2, ENVIRON["P"] " --")==1) {print $1; exit}'; }
trash() { osascript -l JavaScript -e 'ObjC.import("Foundation"); function run(a){ if(!$.NSFileManager.defaultManager.trashItemAtURLResultingItemURLError($.NSURL.fileURLWithPath(a[0]), null, null)) throw new Error("could not move to the Trash"); return "In the Trash: "+a[0]; }' "$1"; }

paint() { # shortcut, color
  local a="$1" tmp z; tmp="$(mktemp -d)"; mkdir "$tmp/i.iconset"
  osascript -l JavaScript "$HERE/icon.js" "$APP" "$(hex "$2")" "$tmp/i.png" >/dev/null
  for z in 16 32 128 256 512; do
    sips -z $z $z "$tmp/i.png" --out "$tmp/i.iconset/icon_${z}x${z}.png" >/dev/null
    sips -z $((z*2)) $((z*2)) "$tmp/i.png" --out "$tmp/i.iconset/icon_${z}x${z}@2x.png" >/dev/null
  done
  iconutil -c icns "$tmp/i.iconset" -o "$a/Contents/Resources/applet.icns"
  rm -f "$a/Contents/Resources/Assets.car"; plutil -remove CFBundleIconName "$a/Contents/Info.plist" 2>/dev/null || true
  rm -rf "$tmp"
}
build() { # shortcut, label, profile, color: always replaces the shortcut at once
  local w a p; w="$(mktemp -d)"; a="$w/l.app"
  osacompile -s -o "$a" "$HERE/launcher.applescript"
  cp "$HERE/launch.sh" "$a/Contents/Resources/"; printf '%s\n%s\n' "$APP" "$3" > "$a/Contents/Resources/multiconta.conf"
  p="$a/Contents/Info.plist"
  plutil -replace CFBundleIdentifier -string "local.claude-multiconta.$(slug "$2" | tr '_' '-')" "$p"
  plutil -replace CFBundleName -string "Claude $2" "$p"
  plutil -replace MulticontaLabel -string "$2" "$p"; plutil -replace MulticontaProfile -string "$3" "$p"
  paint "$a" "$4"; codesign --force --sign - "$a" 2>/dev/null
  if [ -e "$1" ]; then stop_shortcut "$1"; trash "$1" >/dev/null; fi
  mv "$a" "$1"; rm -rf "$w"; codesign --verify --strict "$1"; touch "$1"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$1" || true
}
prof() { if [ "$1" = primary ]; then echo "$SUPPORT/Claude"; else check_label "$1"; echo "$SUPPORT/Claude-$(slug "$1")"; fi; }
# Ends only the shortcut's own process (the running dot), never the account.
stop_shortcut() { ps -axww -o pid=,command= | B="$(cd "$1" && pwd -P)/Contents/MacOS/" awk '{p=$1; sub(/^ *[0-9]+ /,""); if (index($0,ENVIRON["B"])==1) print p}' | while read -r x; do kill "$x" 2>/dev/null || true; done; }

cmd="${1:-}"; [ $# -gt 0 ] && shift
LABEL=""; COLOR=""; PRIMARY=0; WITHP=0; ADOPT=0
if [[ "$cmd" =~ ^(create|color|remove)$ ]]; then
  while [ $# -gt 0 ]; do case "$1" in
    --label) LABEL="${2:-}"; shift 2 || die "missing name";; --color) COLOR="${2:-}"; shift 2 || die "missing color";;
    --primary) PRIMARY=1; shift;; --adopt) ADOPT=1; shift;; --with-profile) WITHP=1; shift;; *) die "unknown option: $1";; esac; done
  check_label "$LABEL"
fi
LAUNCHER="$DEST/Claude $LABEL.app"

case "$cmd" in
doctor)
  [ "$(uname)" = Darwin ] || die "macOS only"
  [ -d "$APP" ] || die "Claude not found at $APP"
  echo "macOS: $(sw_vers -productVersion)"; echo "Claude: $(plist "$APP" CFBundleShortVersionString)"; echo "Shortcuts go to: $DEST"
  echo "Existing profiles:"; find "$SUPPORT" -maxdepth 1 -type d -name 'Claude*' -exec basename {} \; | sed 's/^/  /'
  echo "Running Claudes:"; mains | awk -F'\t' '{print "  pid " $1 "  " ($2=="" ? "(primary)" : $2)}'
  ;;
test)
  T="$(cd "$(mktemp -d)" && pwd -P)/profile"
  open -n -a "$APP" --args --user-data-dir="$T"; P=""
  for _ in $(seq 60); do P="$(pid_of "$T")"; [ -n "$P" ] && [ -e "$T/Local State" ] && break; sleep 0.25; done
  ok=0; [ -n "$P" ] && [ -e "$T/Local State" ] && ok=1
  [ -n "$P" ] && kill "$P" 2>/dev/null
  for _ in $(seq 40); do ps -axww -o command= | grep -F "$T" | grep -qv grep || break; sleep 0.25; done
  rm -rf "$(dirname "$T")"
  [ $ok = 1 ] || die "this Claude version did not isolate the profile. Stop here."
  echo "OK: Claude opens separate profiles on this Mac."
  ;;
create)
  [ -d "$APP" ] || die "Claude not found at $APP"; hex "$COLOR" >/dev/null
  mkdir -p "$DEST"; [ -e "$LAUNCHER" ] && die "already exists: $LAUNCHER"
  PROFILE=""
  if [ $PRIMARY = 0 ]; then
    PROFILE="$SUPPORT/Claude-$(slug "$LABEL")"
    if [ -e "$PROFILE" ] && [ ! -e "$PROFILE/$MARK" ]; then
      [ $ADOPT = 1 ] && [ -e "$PROFILE/Local State" ] || die "$PROFILE already exists and was not created by this tool. Pick another name, or use --adopt if it is an account you set up by hand."
    fi
  fi
  build "$LAUNCHER" "$LABEL" "$PROFILE" "$COLOR"
  if [ -n "$PROFILE" ]; then mkdir -p "$PROFILE"; echo "$LABEL" > "$PROFILE/$MARK"; fi
  echo "Created: $LAUNCHER"; echo "Profile: ${PROFILE:-primary (untouched)}"
  ;;
color)
  ours "$LAUNCHER" || die "shortcut not found: $LAUNCHER"; hex "$COLOR" >/dev/null
  build "$LAUNCHER" "$LABEL" "$(plist "$LAUNCHER" MulticontaProfile)" "$COLOR"; echo "Rebuilt: $LAUNCHER"
  ;;
list)
  for a in "$DEST"/Claude\ *.app; do ours "$a" || continue; p="$(plist "$a" MulticontaProfile)"
    r="$(pid_of "$p")"; printf '%s\t%s\t%s\n' "$(plist "$a" MulticontaLabel)" "${p:-primary}" "${r:+running (pid $r)}"; done
  ;;
plugins)
  [ "${1:-}" = export ] && [ $# = 3 ] || die "usage: plugins export NAME|primary FOLDER"
  S="$(prof "$2")"; mkdir -p "$3"; O="$(cd "$3" && pwd)"; n=0
  while IFS= read -r m; do
    d="$(dirname "$(dirname "$m")")"; name="$(plutil -extract name raw -o - "$m" 2>/dev/null | tr -cd 'A-Za-z0-9._-')"
    [ -n "$name" ] || continue; [ -e "$O/$name.zip" ] && die "already exists: $O/$name.zip"
    (cd "$d" && zip -qr "$O/$name.zip" . -x '*.DS_Store' '*/.env' '.env' '*/node_modules/*'); echo "Exported: $O/$name.zip"; n=$((n+1))
  done < <(find "$S/local-agent-mode-sessions" -path '*/rpm/plugin_*/.claude-plugin/plugin.json' 2>/dev/null)
  [ $n -gt 0 ] || echo "No account plugins found."
  ;;
chats)
  sub="${1:-}"; [ $# -gt 0 ] && shift
  case "$sub" in
    list) [ $# = 1 ] || die "pass the account name"; S="$(prof "$1")"; osascript -l JavaScript "$HERE/chats.js" list "$S";;
    copy) [ $# -ge 3 ] || die "usage: chats copy SOURCE TARGET [--apply] ID..."; S="$(prof "$1")"; D="$(prof "$2")"; shift 2; osascript -l JavaScript "$HERE/chats.js" copy "$S" "$D" "$@";;
    *) usage; exit 1;; esac
  ;;
remove)
  ours "$LAUNCHER" || die "shortcut not found: $LAUNCHER"; p="$(plist "$LAUNCHER" MulticontaProfile)"
  if [ -n "$p" ] && [ -n "$(pid_of "$p")" ]; then die "quit Claude $LABEL first (Cmd+Q)"; fi
  stop_shortcut "$LAUNCHER"; trash "$LAUNCHER"
  if [ $WITHP = 1 ] && [ -n "$p" ]; then [ -e "$p/$MARK" ] || die "profile was not created by this tool; left alone: $p"; trash "$p"
  elif [ -n "$p" ]; then echo "Profile kept: $p"; fi
  ;;
*) usage; [ -z "$cmd" ] || exit 1;;
esac
