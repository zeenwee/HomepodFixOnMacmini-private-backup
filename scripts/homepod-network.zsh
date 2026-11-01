#!/bin/zsh
# Restore only the routes used by the tested Ethernet/Wi-Fi setup.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
# At boot only, allow up to 60 seconds for the interfaces to become ready.
# There is no scheduled or ongoing polling after this startup run exits.
for attempt in {1..30}; do
  if ipconfig getifaddr en0 >/dev/null 2>&1 && ipconfig getifaddr en1 >/dev/null 2>&1; then
    break
  fi
  sleep 2
done
ethernet=en0
wifi=en1
homepod=youxishi-40EDCF682EA0.local.
state=/var/db/local.codex.homepod-network
mkdir -p "$state"
chmod 700 "$state"

# Do not install routes against an inactive interface.
if ifconfig "$ethernet" | grep -q 'status: active'; then
  gateway=$(ipconfig getoption "$ethernet" router 2>/dev/null | head -n 1)
  if [[ "$gateway" == <->.<->.<->.<-> ]]; then
    for prefix display in 0.0.0.0/1 0/1 128.0.0.0/1 128.0/1; do
      table=$(netstat -rn -f inet)
      if ! print -r -- "$table" | awk -v d="$display" -v g="$gateway" -v i="$ethernet" '$1==d && $2==g && $4==i {found=1} END {exit !found}'; then
        route -n add -net "$prefix" "$gateway" -ifp "$ethernet" >/dev/null 2>&1 ||
          route -n change -net "$prefix" "$gateway" -ifp "$ethernet" >/dev/null 2>&1
      fi
    done
  fi
fi

if ifconfig "$wifi" | grep -q 'status: active'; then
  addresses=$(dscacheutil -q host -a name "$homepod" | awk '/^ip_address:/ {print $2}' | sort -u)
  [[ -n "$addresses" ]] || exit 0
  # Only use addresses on this Wi-Fi interface's IPv4 subnet.
  wifi_ip=$(ipconfig getifaddr "$wifi" 2>/dev/null)
  mask=$(ipconfig getoption "$wifi" subnet_mask 2>/dev/null)
  [[ -n "$wifi_ip" && -n "$mask" ]] || exit 0
  for address in ${(f)addresses}; do
    awk -v a="$address" -v b="$wifi_ip" -v m="$mask" 'BEGIN {
      split(a,x,"."); split(b,y,"."); split(m,z,".");
      for(i=1;i<=4;i++) {block=256-z[i]; if(block<1 || int(x[i]/block)!=int(y[i]/block)) exit 1}
    }' || continue
    if ! netstat -rn -f inet | awk -v a="$address" -v i="$wifi" '$1==a && $4==i && $3 ~ /S/ {found=1} END {exit !found}'; then
      route -n add -host "$address" -interface "$wifi" >/dev/null 2>&1 ||
        route -n change -host "$address" -interface "$wifi" >/dev/null 2>&1
    fi
    print -r -- "$address" > "$state/homepod-ip"
  done
fi
