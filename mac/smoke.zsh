#!/bin/zsh
set -eu
dir=/Users/welles/Developer/OrcaSmokeTest
f=$dir/.test-$(uuidgen)
[[ ! -e $f ]] || exit 1
./local-cli terminal create --worktree "path:$dir" --command "umask 077; { hostname; id -un; uname -m; pwd; git --version; codex --version; codex login status 2>&1 | grep -Fx 'Logged in using ChatGPT'; echo done; } > '$f'; exit" --json | python3 -c 'import json,sys;r=json.load(sys.stdin);print(r.get("ok"),r.get("error",{}).get("code"));assert r["ok"]'
for i in {1..15}; do
 if [[ -f $f ]] && grep -qx done "$f"; then
   cat "$f"; grep -qx 'Logged in using ChatGPT' "$f" && grep -qx "$dir" "$f" && unlink "$f"; exit
 fi
 sleep 1
done
exit 1
