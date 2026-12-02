#!/bin/bash
# Share VPN - privileged helper used by the Share VPN app (also usable by hand).
#
# Routes the devices that get internet through macOS Internet Sharing (LAN / Ethernet
# adapters, the Mac's Wi-Fi hotspot) into the Mac's VPN interface.
# Turn Internet Sharing on and choose its source/outputs in System Settings first.
#
#   sudo bash share-vpn.sh on        # route Internet Sharing clients through the VPN
#   sudo bash share-vpn.sh off       # stop routing them through the VPN
#   sudo bash share-vpn.sh status
#
# VPN_MODE: auto (detect the VPN interface) | direct (no VPN) | an interface name (utun4, ipsec0...)
#   e.g.  sudo VPN_MODE=utun4 bash share-vpn.sh on
# The rule is temporary (a pf anchor) and disappears on reboot.

export PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 022

ANCHOR="com.apple/260.VPNShare"
STATE="/var/run/sharevpn.state"
PLIST="/Library/Preferences/SystemConfiguration/com.apple.nat.plist"

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo:  sudo bash $0 ${1:-on}"; exit 1
fi

# --- input validation (values may come from the app's saved preferences) ----
valid_iface() { case "$1" in ""|*[!A-Za-z0-9]*) return 1 ;; *) return 0 ;; esac; }

[ -n "$VPN_IF" ] && VPN_MODE="$VPN_IF"          # legacy override
VPN_MODE="${VPN_MODE:-auto}"
case "$VPN_MODE" in
  auto|direct) ;;
  *) valid_iface "$VPN_MODE" || { echo "Invalid VPN interface name."; exit 1; } ;;
esac
if [ -n "$BRIDGE_IF" ]; then valid_iface "$BRIDGE_IF" || { echo "Invalid bridge name."; exit 1; }; fi

# --- detection -------------------------------------------------------------
detect_vpn() {   # the virtual interface that carries the default route
  local i
  i=$(route -n get 8.8.8.8 2>/dev/null | awk '/interface:/{print $2}')
  case "$i" in ipsec*|ppp*|utun*|gif*|tun*|tap*) echo "$i" ;; esac
}

sharing_devices() {   # devices Internet Sharing is configured to share to (+ ap1 for the hotspot)
  /usr/libexec/PlistBuddy -c "Print :NAT:SharingDevices" "$PLIST" 2>/dev/null \
    | awk 'NF && $1!="Array" && $1!="{" && $1!="}" {print $1}'
  case "$(plutil -extract NAT.AirPort.Enabled raw -o - "$PLIST" 2>/dev/null)" in 1|true) echo ap1 ;; esac
}

detect_bridge() {   # the Internet Sharing bridge (not a VM bridge) that has an IPv4 address
  local b d first="" cfg
  cfg=$(sharing_devices)
  for b in $(ifconfig -l); do
    case "$b" in bridge1*) ;; *) continue ;; esac
    ifconfig "$b" | grep -q "inet " || continue
    [ -z "$first" ] && first="$b"
    for d in $cfg; do
      if ifconfig "$b" | grep -q "member: $d "; then echo "$b"; return; fi
    done
  done
  [ -z "$cfg" ] && echo "$first"
}

pf_enabled() { pfctl -s info 2>/dev/null | grep -q "Status: Enabled"; }

# --- VPN routing (pf) --------------------------------------------------------
vpn_off() {
  pfctl -a "$ANCHOR" -F all >/dev/null 2>&1
  rm -f "$STATE"
}

vpn_on() {   # returns 0 on success, 1 if not possible
  local vpn bridge ip mtu mss subnet rules err
  case "$VPN_MODE" in
    direct) vpn_off; echo "OK: shared devices use the direct connection (no VPN)."; return 0 ;;
    auto)   vpn=$(detect_vpn) ;;
    *)      vpn="$VPN_MODE" ;;
  esac
  bridge="${BRIDGE_IF:-$(detect_bridge)}"
  if [ -z "$vpn" ] || ! ifconfig "$vpn" >/dev/null 2>&1; then
    vpn_off
    echo "WARN: no VPN detected. Connect the VPN first (it must carry all internet traffic), or choose Direct."
    return 1
  fi
  if [ -z "$bridge" ]; then
    vpn_off
    echo "WARN: Internet Sharing is not running. Turn it on in System Settings > General > Sharing first."
    return 1
  fi
  ip=$(ifconfig "$bridge" | awk '/inet /{print $2; exit}')
  subnet="${ip%.*}.0/24"
  mtu=$(ifconfig "$vpn" | awk '/mtu/{print $NF; exit}')
  case "$mtu" in ""|*[!0-9]*) mtu=1280 ;; esac
  mss=$(( mtu - 40 ))
  sysctl -w net.inet.ip.forwarding=1 >/dev/null
  # Internet Sharing forces its clients out through the physical link ("rtable 11").
  # A "quick" route-to rule in an earlier anchor overrides that and sends them to the VPN.
  rules=$(cat <<EOF
table <lan_local> const { $subnet, 224.0.0.0/4, 255.255.255.255 }
scrub on $vpn all no-df max-mss $mss
nat on $vpn inet from $subnet to any -> ($vpn)
pass in quick on $bridge route-to $vpn inet from $subnet to ! <lan_local> keep state
EOF
)
  if ! err=$(printf '%s\n' "$rules" | pfctl -a "$ANCHOR" -f - 2>&1); then
    echo "pf error:"; echo "$err" | grep -v "ALTQ"; return 1
  fi
  pf_enabled || pfctl -E >/dev/null 2>&1
  printf 'vpn=%s\nbridge=%s\nsubnet=%s\n' "$vpn" "$bridge" "$subnet" > "$STATE"
  chmod 644 "$STATE"
  echo "OK: devices on $subnet now exit through $vpn."
  return 0
}

case "${1:-on}" in
  on)
    vpn_on; exit $?
    ;;

  off)
    vpn_off
    echo "OK: VPN routing removed. Shared devices use the direct connection again."
    ;;

  status)
    echo "VPN interface: $(detect_vpn)"
    echo "Sharing bridge: $(detect_bridge)"
    if [ -f "$STATE" ]; then echo "Rule: ACTIVE"; cat "$STATE"; else echo "Rule: not active"; fi
    ;;

  *) echo "usage: sudo bash $0 [on|off|status]"; exit 1 ;;
esac
