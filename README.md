<p align="center"><img src="assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN for macOS

**English** | [فارسی](docs/README.fa.md) | [中文](docs/README.zh-CN.md) | [Español](docs/README.es.md) | [हिन्दी](docs/README.hi.md) | [العربية](docs/README.ar.md) | [Français](docs/README.fr.md) | [Português](docs/README.pt-BR.md) | [Русский](docs/README.ru.md) | [日本語](docs/README.ja.md) | [Deutsch](docs/README.de.md) | [Türkçe](docs/README.tr.md)

**⬇ [Download for macOS (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

Send the devices that use your Mac's **Internet Sharing**, such as a **PlayStation**, other computers on a LAN cable, or the Mac's own Wi-Fi hotspot, through your Mac's **VPN**.

macOS Internet Sharing normally hands the Mac's *physical* connection to connected devices, so they skip the VPN. Share VPN routes those devices into the Mac's VPN interface instead.

- English and Persian (فارسی) interface, with right-to-left layout for Persian
- Auto-detects the VPN interface, or you pick one, or send shared traffic **directly**
- Shows your current Internet Sharing source and outputs (set in System Settings)
- One click to apply or remove the VPN routing
- Works with any VPN that creates a virtual interface: IKEv2, L2TP, WireGuard, OpenVPN (see the table below)

## Video tutorial

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [Watch the 90-second setup guide (English, with captions)](https://youtu.be/yGxkIfRAlWg)

## Install

1. Open the [latest release](https://github.com/plaipa/mac-vpn-share/releases/latest), scroll down to **Assets** and download `Share-VPN-<version>.dmg` (there is also a `.zip`).
2. Open the disk image and drag **Share VPN.app** onto the **Applications** folder shown next to it.
3. The first time, macOS will warn that the app is from an unidentified developer (it is ad-hoc signed, not notarized). Either **right-click the app → Open → Open**, or run:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

Requires macOS 14 or later (Apple Silicon and Intel).

### Build from source

You need the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # builds for your Mac and installs to /Applications
bash build-release.sh    # universal build + zip in dist/
```

## Use

1. **Connect your VPN** on the Mac (it should carry all internet traffic).
2. In *System Settings → General → Sharing → Internet Sharing*, turn sharing on and choose the **source** (for example Wi-Fi or iPhone USB) and the **outputs** (the adapter your PlayStation or LAN is plugged into, and/or the Wi-Fi hotspot).
3. Open **Share VPN** and set **Send shared traffic through** to *VPN (auto-detect)*, a specific VPN interface, or *Direct*.
4. Press **Apply** and enter your Mac password.
5. On the PlayStation: plug in the cable and set the network to **automatic (DHCP)**.

Press **Apply** again after a reboot, after the VPN reconnects, or after you change Internet Sharing. **Remove VPN routing** sends the shared devices back to the direct connection.

### Wi-Fi hotspot

If you turn on the Mac's Wi-Fi hotspot in System Settings, its devices use the same bridge and are routed through the VPN too. The Mac's Wi-Fi can't be the internet source and a hotspot at the same time: use **iPhone USB** (cable) or **Ethernet** as the source.

### Why can't the app change the source and outputs?

macOS doesn't let apps start or restart the Internet Sharing service (System Integrity Protection), so only System Settings can control it. Share VPN shows what you set there and manages only the VPN routing.

## How it works

Internet Sharing creates a bridge (`bridge100`) and NATs its clients out of the physical interface, forcing them there with a pf rule (`rtable 11`). That is why they bypass the VPN. Share VPN adds a small pf anchor (`com.apple/260.VPNShare`) that:

1. routes traffic arriving on the bridge into the VPN interface (`pass in quick … route-to <vpn>`, which overrides Internet Sharing's own rule),
2. NATs it on the VPN interface (`nat on <vpn> … -> (<vpn>)`),
3. clamps TCP MSS to the VPN's MTU.

The app never edits your Internet Sharing settings; it only reads them to find the right bridge. The rule is **temporary**: it disappears on reboot or when the VPN reconnects. Open the app and press **Apply** again.

The privileged work is in [`share-vpn.sh`](share-vpn.sh) (also usable by hand: `sudo bash share-vpn.sh status`).

## Compatibility

| VPN type | Typical interface | Status |
|---|---|---|
| IKEv2 | `ipsec0` | Tested |
| L2TP | `ppp0` | Should work, untested |
| WireGuard | `utunN` | Should work, untested |
| OpenVPN | `utunN` | Should work, untested |
| V2Box, Star VPN and similar | `utunN` | Only in VPN/TUN mode, not in proxy mode |

Tested on macOS 27 (Apple Silicon) with a Wi-Fi source and a USB Ethernet output. Devices on the Mac's Wi-Fi hotspot have also been confirmed to work. Reports and pull requests are welcome.

## Limitations and notes

- **Temporary rule:** re-apply after a reboot or a VPN reconnect.
- **If the VPN drops, shared devices should lose internet.** Their traffic is routed only into the VPN interface, so it shouldn't fall back to your real connection, but this isn't verified in every situation. Don't rely on it as a kill switch.
- **Proxy-only apps** (HTTP/SOCKS, no virtual interface) can't be shared this way.
- **Split tunnel:** auto-detect only finds a VPN that carries the default route. Pick the interface manually from the list instead.
- **PlayStation NAT type** will likely be *Strict* (Type 3) because of several NAT layers. If it's slow, set the console's MTU to 1280.
- **Internet Sharing is set in System Settings:** the app can't change its source or outputs on current macOS, and its config isn't a public API. The app only reads it.

## Uninstall

1. Open the app and press **Remove VPN routing**.
2. Delete `/Applications/Share VPN.app`.
3. Optional cleanup (the rule disappears on reboot anyway; older versions also kept a settings backup):

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Security

The app asks for your admin password and runs `share-vpn.sh` as root through macOS's standard authorization dialog. The script lives inside the app bundle: install the app as an administrator and don't keep it in a folder other programs can write to. Read the script before you run it; it's short.

## Legal and privacy

- **No data collection:** the app has no network code and no analytics. It only changes network settings on your Mac and reads them back.
- **Your responsibility:** using a VPN and sharing a connection with other devices may be restricted by law, by your VPN provider's terms or by your network's rules in some countries and networks. This project doesn't provide a VPN service; it only shares a VPN connection you already have. You are responsible for complying with the rules that apply to you.
- **Trademarks:** PlayStation is a trademark of Sony Interactive Entertainment Inc.; macOS, Mac, iPhone and Apple are trademarks of Apple Inc.; WireGuard is a registered trademark of Jason A. Donenfeld; OpenVPN is a registered trademark of OpenVPN Inc. They are used only to describe compatibility. This project is independent and is not affiliated with or endorsed by them.

## License

[MIT](LICENSE). No warranty: it changes system network settings, so use it at your own risk.
