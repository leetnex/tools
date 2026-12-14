#!/bin/zsh
set -eu
D="$HOME/Library/Application Support/MacMiniSetup"
cmd=''
for a in "$@"; do
 case "$a" in
  INCY|Karing|Xcode|Pages|Keynote|Numbers|Developer|TestFlight) ;;
  *) exit 2 ;;
 esac
 src="/Applications/$a.app"
 [[ -d "$src" && ! -L "$src" && ! -e "$HOME/.Trash/$a.app" ]] || continue
 if ps -axo comm | grep -Fq "$src/"; then echo "Active $a"; continue; fi
 cmd+="/bin/mv -n '$src' '/Users/welles/.Trash/$a.app'"$'\n'
done
if [[ -n "$cmd" ]]; then
 /usr/bin/osascript -e 'on run argv' -e 'do shell script (item 1 of argv) with administrator privileges with prompt "Переместить выбранные приложения в Корзину"' -e 'end run' "$cmd"
 for a in "$@"; do
  [[ ! -e "/Applications/$a.app" && -d "$HOME/.Trash/$a.app" ]] && print "$a.app" | tee -a "$D/trashed"
 done
fi
