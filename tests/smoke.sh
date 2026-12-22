#!/bin/bash
# Runs without opening Claude or touching real accounts. Needs Claude installed.
set -uo pipefail
M="$(cd "$(dirname "$0")/.." && pwd)/skills/claude-multiconta/scripts/multiconta.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT; mkdir "$T/apps" "$T/sup"
export MULTICONTA_DEST="$T/apps" MULTICONTA_SUPPORT="$T/sup"
bad=0; ok() { if "${@:2}" >/dev/null 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; bad=1; fi; }; no() { if "${@:2}" >/dev/null 2>&1; then echo "FAIL  $1"; bad=1; else echo "ok    $1"; fi; }
ORG=11111111-1111-1111-1111-111111111111; ORG2=22222222-2222-2222-2222-222222222222
A="$T/sup/Claude/claude-code-sessions/$ORG/$ORG"; B="$T/sup/Claude-Dois/claude-code-sessions/$ORG2/$ORG2"; mkdir -p "$A"
F=local_aaaaaaaa-0000-0000-0000-000000000000.json
echo '{"title":"Olá \"ação\"","cwd":"/tmp","lastActivityAt":1,"remoteMcpServersConfig":[{"url":"secret"}]}' > "$A/$F"; H="$(shasum < "$A/$F")"
ok "creates shortcut" "$M" create --label Dois --color purple
ok "valid signature" codesign --verify --strict "$T/apps/Claude Dois.app"
no "refuses duplicate" "$M" create --label Dois --color purple
no "refuses bad name" "$M" create --label 'a";b' --color purple
no "refuses bad color" "$M" create --label Tres --color banana
mkdir "$T/sup/Claude-3p"; no "refuses foreign folder" "$M" create --label 3p --color purple
no "refuses copy before sign-in" "$M" chats copy primary Dois aaaaaaaa
mkdir -p "$B"; ok "dry run" "$M" chats copy primary Dois aaaaaaaa; no "dry run writes nothing" test -e "$B/$F"
ok "copies" "$M" chats copy primary Dois --apply aaaaaaaa; ok "keeps title" grep -q 'Olá' "$B/$F"
no "drops connectors" grep -q secret "$B/$F"; ok "source untouched" test "$H" = "$(shasum < "$A/$F")"
ok "recolors" "$M" color --label Dois --color '#1AA5B8'
exit $bad
