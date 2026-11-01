#!/bin/zsh
set -e
source_dir=${0:A:h}
install -d -o root -g wheel -m 755 /Library/PrivilegedHelperTools
install -o root -g wheel -m 755 "$source_dir/homepod-network.zsh" /Library/PrivilegedHelperTools/local.codex.homepod-network.zsh
install -o root -g wheel -m 644 "$source_dir/local.codex.homepod-network.plist" /Library/LaunchDaemons/local.codex.homepod-network.plist
/usr/sbin/networksetup -setv6off Ethernet
/usr/sbin/networksetup -setv6LinkLocal Wi-Fi
/usr/sbin/networksetup -ordernetworkservices Wi-Fi Ethernet 'Thunderbolt Bridge' Tailscale
/bin/launchctl bootstrap system /Library/LaunchDaemons/local.codex.homepod-network.plist
