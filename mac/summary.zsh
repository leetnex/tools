#!/bin/zsh
D="$HOME/Library/Application Support/MacMiniSetup"
for f in "$D"/{before,after,server,lan}-*(N); do
 echo ${f:t}
 awk '/percentage:/{print $NF}/pressure_level|vm.swapusage|Swapins:|Swapouts:|PhysMem:/{print}/\/System\/Volumes\/Data/{printf "%.3f GiB\n",$4/1048576}' "$f"
 tail -25 "$f" | head -6
done
