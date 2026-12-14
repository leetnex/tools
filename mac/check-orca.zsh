#!/bin/zsh
set -eu
D="$HOME/Library/Application Support/MacMiniSetup"
launchctl list | grep local.welles.orcad
/usr/sbin/lsof -nP -iTCP:6769 -sTCP:LISTEN
"$D/orca-service" status 2>/dev/null | /usr/bin/python3 -c 'import json,sys;r=json.load(sys.stdin)["result"];print({k:{a:b for a,b in v.items() if isinstance(b,(int,bool))} for k,v in r.items() if isinstance(v,dict)});assert r["runtime"]["reachable"]'
