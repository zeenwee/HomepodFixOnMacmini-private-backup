#!/bin/zsh
set -e
if (( EUID != 0 )); then
  exec /usr/bin/sudo /bin/zsh "$0"
fi
/bin/launchctl bootout system/local.codex.homepod-network 2>/dev/null || true
for prefix in 0.0.0.0/1 128.0.0.0/1; do
  /sbin/route -n delete -net "$prefix" 2>/dev/null || true
done
if [[ -f /var/db/local.codex.homepod-network/homepod-ip ]]; then
  address=$(cat /var/db/local.codex.homepod-network/homepod-ip)
  if [[ "$address" == <->.<->.<->.<-> ]]; then
    /sbin/route -n delete -host "$address" -interface en1 2>/dev/null || true
  fi
fi
/usr/sbin/networksetup -setv6automatic Ethernet
/usr/sbin/networksetup -setv6automatic Wi-Fi
/usr/sbin/networksetup -ordernetworkservices Ethernet Wi-Fi 'Thunderbolt Bridge' Tailscale
rm -f /Library/LaunchDaemons/local.codex.homepod-network.plist /Library/PrivilegedHelperTools/local.codex.homepod-network.zsh
rm -f /var/db/local.codex.homepod-network/homepod-ip
rmdir /var/db/local.codex.homepod-network 2>/dev/null || true
print '已移除自动恢复任务，并恢复网线优先及自动 IPv6。'
