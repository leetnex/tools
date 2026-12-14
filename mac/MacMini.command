#!/bin/zsh
set -eu
umask 077
D="$HOME/Library/Application Support/MacMiniSetup"
p="$HOME/Library/LaunchAgents/local.welles.orcad.plist"
target="gui/$UID/local.welles.orcad"
[[ "$UID" == 501 ]] || exit 1
case "${1:-status}" in
 status)
   launchctl list | grep -E 'local.welles.(orcad|msi-key)' || true
   cat "$D/address"
   /usr/sbin/lsof -nP -iTCP:6769 -sTCP:LISTEN
   "$D/orca-service" status | /usr/bin/python3 -c 'import json,sys;r=json.load(sys.stdin)["result"];print("Server PID",r["app"]["pid"],"reachable",r["runtime"]["reachable"]);assert r["runtime"]["reachable"]' ;;
 stop) launchctl bootout "$target" ;;
 start) launchctl bootstrap gui/501 "$p" ;;
 restart|lan|local)
   if [[ "$1" == lan ]]; then
     ip=$(/usr/sbin/ipconfig getifaddr en0)
     [[ "$ip" == "${2:-}" ]] || { echo "Проверьте адрес Ethernet"; exit 1; }
     case "$ip" in
      192.168.<0-255>.<1-254>|10.<0-255>.<0-255>.<1-254>|172.<16-31>.<0-255>.<1-254>) ;;
      *) exit 64 ;;
     esac
   elif [[ "$1" == local ]]; then ip=127.0.0.1
   else ip=$(<"$D/address")
   fi
   if launchctl print "$target" >/dev/null 2>&1; then launchctl bootout "$target"; /bin/sleep 4; fi
   for i in {1..30}; do
     /usr/sbin/lsof -nP -iTCP:6769 -sTCP:LISTEN >/dev/null || break
     /bin/sleep 1
   done
   /usr/sbin/lsof -nP -iTCP:6769 -sTCP:LISTEN >/dev/null && exit 1
   print -r -- "$ip" > "$D/address"
   launchctl bootstrap gui/501 "$p" ;;
 pair|devices|revoke) exec "$D/orca-service" "$@" ;;
 kvm) exec /bin/zsh "$HOME/MSI-Mac.command" check ;;
 *) exit 2 ;;
esac
