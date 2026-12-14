#!/bin/zsh
set -eu
D="$HOME/Library/Application Support/MacMiniSetup"
for a in "$@"; do
 case "$a" in
  INCY|Karing|Xcode|'Google Chrome'|Antigravity|'Antigravity IDE'|Pages|Keynote|Numbers|Developer|TestFlight) ;;
  *) exit 2 ;;
 esac
 src="/Applications/$a.app"
 [[ -d "$src" && ! -L "$src" && ! -e "$HOME/.Trash/$a.app" ]] || continue
 if ps -axo comm | grep -Fq "$src/"; then echo "Active $a"; continue; fi
 if /bin/mv -n "$src" "$HOME/.Trash/" && [[ ! -e "$src" ]]; then print "$a.app" | tee -a "$D/trashed"; fi
done
