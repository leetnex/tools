#!/bin/zsh
set -eu
umask 077
cd /Users/welles/Desktop/Code
dest=TGparse
case "${1:-}" in
 move)
   [[ ! -e $dest && ! -L $dest ]] || exit 1
   items=(*(DN))
   mkdir -m700 "$dest"
   for f in "${items[@]}"; do
     [[ $f == Tools || $f == .DS_Store ]] || /bin/mv -n "./$f" "$dest/"
   done ;;
 undo)
   [[ -d $dest && ! -L $dest ]] || exit 1
   for f in "$dest"/*(DN); do
     [[ ! -e ${f:t} && ! -L ${f:t} ]] || { print 'Имя занято, отмена'; exit 2; }
   done
   for f in "$dest"/*(DN); do /bin/mv -n "$f" ./; done
   rmdir "$dest" ;;
 *) exit 2 ;;
esac
