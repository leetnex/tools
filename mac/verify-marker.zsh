#!/bin/zsh
set -eu
cd /Users/welles/Developer/OrcaSmokeTest
files=(orca-check.????????(N.))
[[ ${#files} -eq 1 ]] || exit 1
f=$files[1]
[[ -O "$f" && ! -L "$f" && ! -s "$f" && $(stat -f '%l:%Lp' "$f") == 1:600 && "$f" =~ '^orca-check\.[a-zA-Z0-9]{8}$' ]] || exit 2
stat -f '%Su %z %l %Sp %SB' "$f"
