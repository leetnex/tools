#!/bin/zsh
set -eu
umask 077
D="/Users/welles/Library/Application Support/MacMiniSetup"
bd=/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay
case "${1:-check}" in
  hotkey)
    if [[ ! -f "$D/live" ]]; then /bin/date '+%F %T' >> "$D/test"; exit; fi
    exec /bin/zsh /Users/welles/MSI-Mac.command return ;;
  check|return) ;;
  *) exit 2 ;;
esac
[[ -x $bd ]] && /usr/bin/pgrep -x BetterDisplay >/dev/null || exit 3
ids=$("$bd" get -nameLike=401QR -identifiers) || exit 4
[[ $(print -r -- "$ids" | /usr/bin/plutil -extract name raw -) == "MSI MAG401QR" &&
   $(print -r -- "$ids" | /usr/bin/plutil -extract tagID raw -) == 2 &&
   $(print -r -- "$ids" | /usr/bin/grep -c '"tagID"') == 1 ]] || exit 4
if [[ ${1:-check} == check ]]; then
 for i in 1 2 3 4 5; do
   if value=$("$bd" get -nameLike=401QR -feature=ddc -vcp=0x60 -value 2>/dev/null) && [[ $value == <0-255> ]]; then
     printf '%d (0x%02X)\n' "$value" "$value"; exit 0
   fi
   /bin/sleep 1
 done
 print -u2 'DDC unavailable'; exit 5
fi
/bin/mkdir "$D/busy" || exit 6
trap '/bin/sleep 3; /bin/rmdir "$D/busy"' EXIT
/bin/date '+%F %T' >> "$D/attempts"
"$bd" set -nameLike=401QR -feature=ddc -vcp=0x60 -value=15
