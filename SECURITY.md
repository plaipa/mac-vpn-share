# Security policy

## Reporting a vulnerability

Please open a GitHub issue titled **"Security"** that says you found a problem **without publishing exploit details**, and ask for a private way to share them. I'll move the conversation to a private channel and fix it before details become public.

Only the latest release is supported.

## Threat model and known limits

- `share-vpn.sh` runs **as root**, started by the app through macOS's standard authorization dialog (`osascript … with administrator privileges`). The script lives inside the app bundle. If the bundle is writable by other programs running as your user, those programs could change the script before you run it. Install the app as an administrator (so `/Applications/Share VPN.app` is owned by an admin account) and don't keep it in a folder other programs can write to.
- All values the app passes to the script (interface names, service IDs, device names) are checked against a strict character set in the script before use, and are single-quoted by the app. The script fixes `PATH` to system directories.
- The app is **ad-hoc signed and not notarized**. Check the SHA-256 shown in the release notes against the file you downloaded.
- The app contains no network code and collects no data.
- The pf rule routes shared traffic into the VPN interface only, so it should not fall back to your real connection if the VPN drops. This hasn't been verified in every situation. Don't rely on it as a kill switch.
- The app only **reads** Internet Sharing's settings (`/Library/Preferences/SystemConfiguration/com.apple.nat.plist`, which isn't a public API) to find the right bridge. It never writes them, and it doesn't start, stop or restart Internet Sharing. The only system changes it makes are one pf anchor (`com.apple/260.VPNShare`), which **Remove VPN routing** deletes, and `net.inet.ip.forwarding=1`, which Internet Sharing already turns on. Both reset on reboot.
- If you used an earlier version (2.0.x), it may have left a settings backup in `/Library/Application Support/ShareVPN/`; it is safe to delete.
