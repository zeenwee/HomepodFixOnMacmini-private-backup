#!/bin/zsh
set -e
/usr/sbin/networksetup -setv6off 'Ethernet'
/usr/sbin/networksetup -setv6LinkLocal 'Wi-Fi'
/usr/bin/killall -9 AirPlayXPCHelper
