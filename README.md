<p align="center"><img src="assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN for macOS

**English** | [فارسی](docs/README.fa.md) | [中文](docs/README.zh-CN.md) | [Español](docs/README.es.md) | [हिन्दी](docs/README.hi.md) | [العربية](docs/README.ar.md) | [Français](docs/README.fr.md) | [Português](docs/README.pt-BR.md) | [Русский](docs/README.ru.md) | [日本語](docs/README.ja.md) | [Deutsch](docs/README.de.md) | [Türkçe](docs/README.tr.md)

Share your Mac's **VPN** with a **PlayStation**, other computers on a LAN cable, or the Mac's own Wi-Fi hotspot, from one small app.

macOS Internet Sharing normally hands the Mac's *physical* connection to connected devices, so they skip the VPN. Share VPN routes those devices into the Mac's VPN interface instead, and can also configure Internet Sharing itself (source and outputs) so you don't have to dig through System Settings.

- English and Persian (فارسی) interface, with right-to-left layout for Persian
- Pick the **physical connection** (Wi-Fi, iPhone USB, Ethernet)
- Send shared traffic through the **VPN** (auto-detected, or a chosen interface) or **directly**
- Choose the **outputs**: Ethernet / USB LAN adapters and the Mac's Wi-Fi hotspot
- One-click **Turn off** and **Restore original settings** (a backup of your Internet Sharing settings is kept)
- Works with any VPN that creates a virtual interface: IKEv2, L2TP, WireGuard, OpenVPN (see [Compatibility](#compatibility))

## Install

1. Download `Share-VPN-<version>.zip` from the [latest release](https://github.com/plaipa/mac-vpn-share/releases/latest) and unzip it.
2. Drag **Share VPN.app** into `/Applications`.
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
2. Open **Share VPN**.
3. Choose the **Physical connection** (for example Wi-Fi or iPhone USB).
4. Set **Send shared traffic through** to *VPN (auto-detect)*, a specific VPN interface, or *Direct*.
5. Tick the **outputs**: the adapter your PlayStation or LAN is plugged into, and/or the **Mac Wi-Fi hotspot**.
6. Press **Apply** and enter your Mac password. Internet Sharing restarts, which interrupts sharing for a few seconds.
7. On the PlayStation: plug in the cable and set the network to **automatic (DHCP)**.

### Wi-Fi hotspot

The Mac's Wi-Fi can't be the internet source and a hotspot at the same time. To use the hotspot, set the physical connection to **iPhone USB** (cable) or **Ethernet**. Set the hotspot name and password once in *System Settings → General → Sharing → Internet Sharing*; the app keeps them and only switches the hotspot on or off.

## How it works

Internet Sharing creates a bridge (`bridge100`) and NATs its clients out of the physical interface, forcing them there with a pf rule (`rtable 11`). That is why they bypass the VPN. Share VPN adds a small pf anchor (`com.apple/260.VPNShare`) that:

1. routes traffic arriving on the bridge into the VPN interface (`pass in quick … route-to <vpn>`, which overrides Internet Sharing's own rule),
2. NATs it on the VPN interface (`nat on <vpn> … -> (<vpn>)`),
3. clamps TCP MSS to the VPN's MTU.

The Internet Sharing options are written to `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` with `PlistBuddy`, then the sharing service is restarted. The first time, your original file is saved to `/Library/Application Support/ShareVPN/`.

The pf rule is **temporary**: it disappears on reboot or when the VPN reconnects. Open the app and press **Apply** again.

The privileged work is in [`share-vpn.sh`](share-vpn.sh) (also usable by hand: `sudo bash share-vpn.sh status`).

## Compatibility

| VPN type | Typical interface | Status |
|---|---|---|
| IKEv2 | `ipsec0` | Tested |
| L2TP | `ppp0` | Should work, untested |
| WireGuard | `utunN` | Should work, untested |
| OpenVPN | `utunN` | Should work, untested |
| V2Box, Star VPN and similar | `utunN` | Only in VPN/TUN mode, not in proxy mode |

Tested on macOS 27 (Apple Silicon) with a Wi-Fi source and a USB Ethernet output. Wi-Fi hotspot output and the Turn off / Restore buttons are implemented but less tested. Reports and pull requests are welcome.

## Limitations and notes

- **Temporary rule:** re-apply after a reboot or a VPN reconnect.
- **VPN drops = no internet** for shared devices. Their traffic is routed only into the VPN, so your real IP isn't exposed.
- **Proxy-only apps** (HTTP/SOCKS, no virtual interface) can't be shared this way.
- **Split tunnel:** auto-detect only finds a VPN that carries the default route. Pick the interface manually from the list instead.
- **PlayStation NAT type** will likely be *Strict* (Type 3) because of several NAT layers. If it's slow, set the console's MTU to 1280.
- **Undocumented settings:** Internet Sharing's config file isn't a public API. Future macOS versions may change it. Use **Restore original settings** if anything looks wrong.

## Uninstall

1. Open the app and press **Restore original settings**.
2. Delete `/Applications/Share VPN.app`.
3. Optional cleanup:

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Security

The app asks for your admin password and runs `share-vpn.sh` as root through macOS's standard authorization dialog. The script lives inside the app bundle: install the app as an administrator and don't keep it in a folder other programs can write to. Read the script before you run it; it's short.

## License

[MIT](LICENSE). No warranty: it changes system network settings, so use it at your own risk.
