#!/bin/bash
# Share VPN - privileged helper used by the Share VPN app (also usable by hand).
#
# Shares the Mac's internet (optionally through the active VPN) with devices that
# connect via macOS Internet Sharing: LAN / Ethernet adapters and the Mac's Wi-Fi hotspot.
#
#   sudo bash share-vpn.sh on        # route Internet Sharing clients through the VPN
#   sudo bash share-vpn.sh off       # stop routing them through the VPN
#   sudo bash share-vpn.sh status
#   sudo SOURCE_UUID=.. SOURCE_DEV=en0 DEVICES=en23 WIFI=0 VPN_MODE=auto bash share-vpn.sh apply
#   sudo bash share-vpn.sh stop      # turn Internet Sharing off completely
#   sudo bash share-vpn.sh restore   # put back the Internet Sharing settings from before the app
#
# VPN_MODE: auto (detect the VPN interface) | direct (no VPN) | an interface name (utun4, ipsec0...)
# The VPN rule is temporary (pf anchor) and disappears on reboot.

ANCHOR="com.apple/260.VPNShare"
STATE="/var/run/sharevpn.state"
PLIST="/Library/Preferences/SystemConfiguration/com.apple.nat.plist"
BK="/Library/Application Support/ShareVPN"
PB="/usr/libexec/PlistBuddy"
SVC="system/com.apple.NetworkSharing"

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo:  sudo bash $0 ${1:-on}"; exit 1
fi

# --- detection -------------------------------------------------------------
detect_vpn() {   # the virtual interface that carries the default route
  local i
  i=$(route -n get 8.8.8.8 2>/dev/null | awk '/interface:/{print $2}')
  case "$i" in ipsec*|ppp*|utun*|gif*|tun*|tap*) echo "$i" ;; esac
}
detect_bridge() {   # the Internet Sharing bridge that has an IPv4 address
  local b
  for b in $(ifconfig -l); do
    case "$b" in bridge1*)
      if ifconfig "$b" | grep -q "inet "; then echo "$b"; return; fi ;;
    esac
  done
}

[ -n "$VPN_IF" ] && VPN_MODE="$VPN_IF"          # legacy override
VPN_MODE="${VPN_MODE:-auto}"

# --- VPN routing (pf) --------------------------------------------------------
vpn_off() {
  pfctl -a "$ANCHOR" -F all >/dev/null 2>&1
  rm -f "$STATE"
}

vpn_on() {   # sets VPN_IF / BRIDGE_IF / SUBNET; returns 0 on success, 1 if not possible
  case "$VPN_MODE" in
    direct) vpn_off; echo "OK: shared devices use the direct connection (no VPN)."; return 0 ;;
    auto)   VPN_IF=$(detect_vpn) ;;
    *)      VPN_IF="$VPN_MODE" ;;
  esac
  BRIDGE_IF="${BRIDGE_IF:-$(detect_bridge)}"
  if [ -z "$VPN_IF" ] || ! ifconfig "$VPN_IF" >/dev/null 2>&1; then
    vpn_off
    echo "WARN: no VPN detected, shared devices use the direct connection. Connect the VPN and apply again."
    return 1
  fi
  if [ -z "$BRIDGE_IF" ]; then
    vpn_off
    echo "WARN: Internet Sharing is not running, so there is nothing to route yet."
    return 1
  fi
  local ip mtu mss
  ip=$(ifconfig "$BRIDGE_IF" | awk '/inet /{print $2; exit}')
  SUBNET="${ip%.*}.0/24"
  mtu=$(ifconfig "$VPN_IF" | awk '/mtu/{print $NF; exit}')
  mss=$(( ${mtu:-1280} - 40 ))
  sysctl -w net.inet.ip.forwarding=1 >/dev/null
  # Internet Sharing forces its clients out through the physical link ("rtable 11").
  # A "quick" route-to rule in an earlier anchor overrides that and sends them to the VPN.
  local rules err
  rules=$(cat <<EOF
table <lan_local> const { $SUBNET, 224.0.0.0/4, 255.255.255.255 }
scrub on $VPN_IF all no-df max-mss $mss
nat on $VPN_IF inet from $SUBNET to any -> ($VPN_IF)
pass in quick on $BRIDGE_IF route-to $VPN_IF inet from $SUBNET to ! <lan_local> keep state
EOF
)
  if ! err=$(printf '%s\n' "$rules" | pfctl -a "$ANCHOR" -f - 2>&1); then
    echo "pf error:"; echo "$err" | grep -v "ALTQ"; return 1
  fi
  pfctl -E >/dev/null 2>&1
  printf 'vpn=%s\nbridge=%s\nsubnet=%s\n' "$VPN_IF" "$BRIDGE_IF" "$SUBNET" > "$STATE"
  chmod 644 "$STATE"
  echo "OK: devices on $SUBNET now exit through $VPN_IF."
  return 0
}

# --- Internet Sharing config -------------------------------------------------
pbset() {   # pbset :Path type value
  "$PB" -c "Set $1 $3" "$PLIST" >/dev/null 2>&1 || "$PB" -c "Add $1 $2 $3" "$PLIST" >/dev/null 2>&1
}
restart_sharing() { launchctl kickstart -k "$SVC" >/dev/null 2>&1; }
wait_bridge() {
  local i
  for i in $(seq 1 40); do
    [ -n "$(detect_bridge)" ] && return 0
    sleep 0.5
  done
  return 1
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
    [ -f "$STATE" ] && { echo "Rule: ACTIVE"; cat "$STATE"; } || echo "Rule: not active"
    ;;

  apply)
    case "$SOURCE_UUID$SOURCE_DEV$DEVICES" in *[!A-Za-z0-9,._-]*)
      echo "Invalid characters in settings."; exit 1 ;;
    esac
    SOURCE_NAME=$(printf '%s' "$SOURCE_NAME" | tr -d '"\\$`')
    if [ -z "$SOURCE_UUID" ] || [ -z "$SOURCE_DEV" ]; then echo "No internet source selected."; exit 1; fi
    if [ -z "$DEVICES" ] && [ "$WIFI" != "1" ]; then echo "Select at least one output."; exit 1; fi
    if [ "$WIFI" = "1" ] && [ "$SOURCE_IS_WIFI" = "1" ]; then
      echo "The Wi-Fi hotspot cannot run while Wi-Fi is the internet source."; exit 1
    fi
    if [ "$WIFI" = "1" ] && ! "$PB" -c "Print :NAT:AirPort:NetworkName" "$PLIST" >/dev/null 2>&1; then
      echo "No hotspot is configured yet. Set a hotspot name and password once in System Settings > General > Sharing > Internet Sharing."; exit 1
    fi

    mkdir -p "$BK"
    if [ ! -e "$BK/com.apple.nat.plist.orig" ] && [ ! -e "$BK/no-original" ]; then
      if [ -f "$PLIST" ]; then cp "$PLIST" "$BK/com.apple.nat.plist.orig"; else touch "$BK/no-original"; fi
    fi
    [ -f "$PLIST" ] && cp "$PLIST" "$BK/com.apple.nat.plist.prev"
    [ -f "$PLIST" ] || "$PB" -c "Add :NAT dict" "$PLIST" >/dev/null 2>&1
    "$PB" -c "Print :NAT" "$PLIST" >/dev/null 2>&1 || "$PB" -c "Add :NAT dict" "$PLIST" >/dev/null 2>&1

    pbset :NAT:Enabled bool true
    pbset :NAT:PrimaryService string "$SOURCE_UUID"
    "$PB" -c "Print :NAT:PrimaryInterface" "$PLIST" >/dev/null 2>&1 || "$PB" -c "Add :NAT:PrimaryInterface dict" "$PLIST" >/dev/null 2>&1
    pbset :NAT:PrimaryInterface:Device string "$SOURCE_DEV"
    "$PB" -c "Set :NAT:PrimaryInterface:PrimaryUserReadable \"$SOURCE_NAME\"" "$PLIST" >/dev/null 2>&1 || \
      "$PB" -c "Add :NAT:PrimaryInterface:PrimaryUserReadable string \"$SOURCE_NAME\"" "$PLIST" >/dev/null 2>&1
    "$PB" -c "Delete :NAT:SharingDevices" "$PLIST" >/dev/null 2>&1
    "$PB" -c "Add :NAT:SharingDevices array" "$PLIST" >/dev/null 2>&1
    OLDIFS="$IFS"; IFS=','
    for d in $DEVICES; do [ -n "$d" ] && "$PB" -c "Add :NAT:SharingDevices: string $d" "$PLIST" >/dev/null 2>&1; done
    IFS="$OLDIFS"
    if [ "$WIFI" = "1" ]; then pbset :NAT:AirPort:Enabled bool true; else
      "$PB" -c "Print :NAT:AirPort" "$PLIST" >/dev/null 2>&1 && pbset :NAT:AirPort:Enabled bool false
    fi
    if ! plutil -lint "$PLIST" >/dev/null 2>&1; then
      [ -f "$BK/com.apple.nat.plist.prev" ] && cp "$BK/com.apple.nat.plist.prev" "$PLIST"
      echo "Settings file got corrupted; the previous one was restored."; exit 1
    fi

    restart_sharing
    if ! wait_bridge; then
      echo "WARN: Internet Sharing did not start. Check System Settings > General > Sharing."
      exit 1
    fi
    sleep 1
    echo "OK: Internet Sharing is on (source $SOURCE_DEV -> ${DEVICES:-none}$( [ "$WIFI" = 1 ] && echo ' + Wi-Fi hotspot'))."
    vpn_on
    exit 0
    ;;

  stop)
    vpn_off
    if [ -f "$PLIST" ]; then
      mkdir -p "$BK"; cp "$PLIST" "$BK/com.apple.nat.plist.prev"
      "$PB" -c "Set :NAT:Enabled false" "$PLIST" >/dev/null 2>&1
    fi
    restart_sharing
    echo "OK: Internet Sharing and VPN routing are off."
    ;;

  restore)
    vpn_off
    if [ -f "$BK/com.apple.nat.plist.orig" ]; then
      cp "$BK/com.apple.nat.plist.orig" "$PLIST"
      restart_sharing
      echo "OK: the Internet Sharing settings from before this app were restored."
    elif [ -e "$BK/no-original" ]; then
      "$PB" -c "Set :NAT:Enabled false" "$PLIST" >/dev/null 2>&1
      restart_sharing
      echo "OK: Internet Sharing turned off (there were no settings before this app)."
    else
      echo "Nothing to restore: the app has not changed your settings yet."
    fi
    ;;

  *) echo "usage: sudo bash $0 [on|off|status|apply|stop|restore]"; exit 1 ;;
esac
