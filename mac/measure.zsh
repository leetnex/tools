#!/bin/zsh
set -eu
umask 077
D="$HOME/Library/Application Support/MacMiniSetup"
[[ ${1:-} == (before|after|server|lan) ]] || exit 2
for i in 1 2; do
 f="$D/$1-$i"
 [[ ! -e $f ]] || exit 3
 {
   date
   sysctl -n hw.memsize
   memory_pressure -Q
   sysctl kern.memorystatus_vm_pressure_level vm.swapusage
   vm_stat
   df -kh /
   df -k /System/Volumes/Data
   top -l 1 -n 0 | head -12
   ps -axo pid,ppid,user,rss,%cpu,comm -r | awk 'NR<=16{sub(/^.*\//,"",$6);print $1,$2,$3,$4,$5,$6}'
   ps -axo pid,ppid,rss,comm | sort -k3,3nr | head -25 | awk '{sub(/^.*\//,"",$4);print $1,$2,$3,$4}'
 } > "$f"
 [[ $i == 2 ]] || sleep 30
done
