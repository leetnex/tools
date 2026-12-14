#!/bin/zsh
set -eu
D="$HOME/Library/Application Support/MacMiniSetup"
clang -Os msi.m -framework AppKit -framework Carbon -o "$D/msi-new"
codesign -v "$D/msi-new"
launchctl bootout gui/501/local.welles.msi-key
mv "$D/msi-new" "$D/msi-key"
launchctl bootstrap gui/501 "$HOME/Library/LaunchAgents/local.welles.msi-key.plist"
sleep 1
launchctl list | grep msi-key
