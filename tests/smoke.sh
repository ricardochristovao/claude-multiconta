#!/bin/bash
# Runs without opening Claude or touching real accounts.
# Needs Claude installed, or MULTICONTA_APP pointing to any other app (used in CI).
set -uo pipefail
M="$(cd "$(dirname "$0")/.." && pwd)/skills/claude-multiconta/scripts/multiconta.sh"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT; mkdir "$T/apps" "$T/sup"
export MULTICONTA_DEST="$T/apps" MULTICONTA_SUPPORT="$T/sup" CLAUDE_CONFIG_DIR="$T/cfg"
bad=0; ok() { if "${@:2}" >/dev/null 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; bad=1; fi; }; no() { if "${@:2}" >/dev/null 2>&1; then echo "FAIL  $1"; bad=1; else echo "ok    $1"; fi; }
get() { plutil -extract "$2" raw -o - "$1"; }
ORG=11111111-1111-1111-1111-111111111111; ORG2=22222222-2222-2222-2222-222222222222; CLI=33333333-3333-3333-3333-333333333333
A="$T/sup/Claude/claude-code-sessions/$ORG/$ORG"; B="$T/sup/Claude-Dois/claude-code-sessions/$ORG2/$ORG2"
W="$T/sup/Claude/scratch-workspaces/o/u/scratch-1"; mkdir -p "$A" "$W/sub" "$T/real project"; echo hello > "$W/sub/file.txt"
session() { # id, cli id, cwd, title
  local dir="$CLAUDE_CONFIG_DIR/projects/$(printf %s "$3" | sed 's/[^a-zA-Z0-9]/-/g')"; mkdir -p "$dir/$2/tool-results"; echo r > "$dir/$2/tool-results/1.txt"
  printf '{"type":"user","sessionId":"%s","cwd":"%s","message":{"content":"Olá in %s"}}\n' "$2" "$3" "$3" > "$dir/$2.jsonl"
  printf '{"title":"%s","cliSessionId":"%s","cwd":"%s","originCwd":"%s","lastActivityAt":1,"remoteMcpServersConfig":[{"url":"secret"}]}' "$4" "$2" "$3" "$3" > "$A/local_$1-0000-0000-0000-000000000000.json"
}
session aaaaaaaa $CLI "$W" 'Olá \"ação\"'; session bbbbbbbb ${CLI/333/444} "$T/real project" Project
snap() { { find "$T/sup/Claude" -type f; find "$CLAUDE_CONFIG_DIR/projects" -type f -path "*$CLI*"; } | sort | while read -r f; do shasum "$f"; done | shasum; }
H="$(snap)"
F="$B/local_aaaaaaaa-0000-0000-0000-000000000000.json"; G="$B/local_bbbbbbbb-0000-0000-0000-000000000000.json"
ok "creates shortcut" "$M" create --label Dois --color purple
ok "valid signature" codesign --verify --strict "$T/apps/Claude Dois.app"
no "refuses duplicate" "$M" create --label Dois --color purple
no "refuses bad name" "$M" create --label 'a";b' --color purple
no "refuses bad color" "$M" create --label Tres --color banana
mkdir "$T/sup/Claude-3p"; no "refuses foreign folder" "$M" create --label 3p --color purple; no "adopt needs a real profile" "$M" create --label 3p --color purple --adopt
mkdir "$T/sup/Claude-Old"; touch "$T/sup/Claude-Old/Local State"; ok "adopts a profile made by hand" "$M" create --label Old --color blue --adopt
no "refuses copy before sign-in" "$M" chats copy primary Dois aaaaaaaa
mkdir -p "$B"; ok "dry run" "$M" chats copy primary Dois aaaaaaaa; no "dry run writes nothing" test -e "$F"
ok "copies" "$M" chats copy primary Dois --apply aaaaaaaa bbbbbbbb; ok "keeps title" grep -q 'Olá' "$F"; no "drops connectors" grep -q secret "$F"
C="$(get "$F" cwd)"; N="$(get "$F" cliSessionId)"; J="$(find "$CLAUDE_CONFIG_DIR/projects" -name "$N.jsonl")"
ok "files copied to the new account" test "$(cat "$C/sub/file.txt")" = hello; ok "files live in the new profile" test "${C#"$T/sup/Claude-Dois/"}" != "$C"
no "new history id" test "$N" = "$CLI"; ok "history points to the new folder" test "$(get "$J" cwd)" = "$C"
ok "message text unchanged" grep -qF "Olá in $W" "$J"; ok "tool results copied" test -e "${J%.jsonl}/tool-results/1.txt"
ok "real projects stay in place" test "$(get "$G" cwd)" = "$T/real project"; no "real projects get their own history" test "$(get "$G" cliSessionId)" = "${CLI/333/444}"
ok "source untouched" test "$H" = "$(snap)"
rm -rf "$W"; ok "copy survives deleting the source" test -e "$C/sub/file.txt"
P="$T/sup/Claude/local-agent-mode-sessions/$ORG/$ORG/rpm/plugin_x"; mkdir -p "$P/.claude-plugin"; echo '{"name":"demo"}' > "$P/.claude-plugin/plugin.json"; echo x > "$P/.env"
ok "exports plugins" "$M" plugins export primary "$T/out"; ok "plugin zip is valid" sh -c "unzip -l '$T/out/demo.zip' | grep -q '.claude-plugin/plugin.json'"; no "plugin zip skips .env" sh -c "unzip -l '$T/out/demo.zip' | grep -q ' .env'"
ok "recolors" "$M" color --label Dois --color '#1AA5B8'; ok "still signed" codesign --verify --strict "$T/apps/Claude Dois.app"
exit $bad
