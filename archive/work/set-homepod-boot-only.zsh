#!/bin/zsh
set -e
source_dir=${0:A:h}
backup='/Library/Application Support/CodexHomePodNetwork/backup-before-boot-only'
install -d -o root -g wheel -m 700 "$backup"
cp -p /Library/LaunchDaemons/local.codex.homepod-network.plist "$backup/"
cp -p /Library/PrivilegedHelperTools/local.codex.homepod-network.zsh "$backup/"
plutil -lint "$source_dir/local.codex.homepod-network.plist"
zsh -n "$source_dir/homepod-network.zsh"
launchctl bootout system/local.codex.homepod-network
install -o root -g wheel -m 755 "$source_dir/homepod-network.zsh" /Library/PrivilegedHelperTools/local.codex.homepod-network.zsh
install -o root -g wheel -m 644 "$source_dir/local.codex.homepod-network.plist" /Library/LaunchDaemons/local.codex.homepod-network.plist
launchctl bootstrap system /Library/LaunchDaemons/local.codex.homepod-network.plist
