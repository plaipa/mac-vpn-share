[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | **Deutsch** | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN für macOS

Teile das **VPN** deines Macs mit einer **PlayStation**, anderen Computern am Netzwerkkabel (LAN) oder dem WLAN-Hotspot des Macs – mit einer kleinen App.

Die Internetfreigabe von macOS gibt angeschlossenen Geräten normalerweise die *physische* Verbindung des Macs weiter, sodass sie das VPN umgehen. Share VPN leitet diese Geräte stattdessen in die VPN-Schnittstelle des Macs und kann auch die Internetfreigabe selbst konfigurieren (Quelle und Ausgänge), sodass du nicht in den Systemeinstellungen suchen musst.

- Oberfläche auf Englisch und Persisch (mit Rechts-nach-links-Layout)
- **Physische Verbindung** wählen (WLAN, iPhone USB, Ethernet)
- Geteilten Datenverkehr über das **VPN** (automatisch erkannt oder gewählte Schnittstelle) oder **direkt** senden
- **Ausgänge** wählen: Ethernet-/USB-LAN-Adapter und den WLAN-Hotspot des Macs
- **Ausschalten** und **Ursprüngliche Einstellungen wiederherstellen** mit einem Klick (eine Sicherung deiner Internetfreigabe-Einstellungen bleibt erhalten)
- Funktioniert mit jedem VPN, das eine virtuelle Schnittstelle erzeugt: IKEv2, L2TP, WireGuard, OpenVPN (siehe Kompatibilitätstabelle unten)

## Installation

1. Lade `Share-VPN-<version>.zip` von der [neuesten Version](https://github.com/plaipa/mac-vpn-share/releases/latest) herunter und entpacke sie.
2. Ziehe **Share VPN.app** nach `/Applications`.
3. Beim ersten Start warnt macOS vor einem nicht identifizierten Entwickler (die App ist ad hoc signiert, nicht notarisiert). **Rechtsklick auf die App → Öffnen → Öffnen**, oder führe aus:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

Erfordert macOS 14 oder neuer (Apple Silicon und Intel).

### Aus dem Quellcode bauen

Du brauchst die Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # baut für deinen Mac und installiert nach /Applications
bash build-release.sh    # Universal-Build + Zip in dist/
```

## Benutzung

1. **Verbinde dein VPN** auf dem Mac (es sollte den gesamten Internetverkehr führen).
2. Öffne **Share VPN**.
3. Wähle die **Physical connection** (physische Verbindung), z. B. WLAN oder iPhone USB.
4. Stelle **Send shared traffic through** auf *VPN (auto-detect)*, eine bestimmte VPN-Schnittstelle oder *Direct*.
5. Hake die **Ausgänge** an: den Adapter, an dem PlayStation oder LAN hängt, und/oder den **Mac Wi-Fi hotspot**.
6. Klicke auf **Apply** und gib dein Mac-Passwort ein. Die Internetfreigabe startet neu und ist für einige Sekunden unterbrochen.
7. An der PlayStation: Kabel anschließen und das Netzwerk auf **automatisch (DHCP)** stellen.

### WLAN-Hotspot

Das WLAN des Macs kann nicht gleichzeitig Internetquelle und Hotspot sein. Für den Hotspot setze die physische Verbindung auf **iPhone USB** (Kabel) oder **Ethernet**. Name und Passwort des Hotspots legst du einmalig unter *System Settings → General → Sharing → Internet Sharing* fest; die App behält sie und schaltet den Hotspot nur ein oder aus.

## So funktioniert es

Die Internetfreigabe erzeugt eine Bridge (`bridge100`) und führt für ihre Clients NAT über die physische Schnittstelle aus – erzwungen durch eine pf-Regel (`rtable 11`). Deshalb umgehen sie das VPN. Share VPN fügt einen kleinen pf-Anchor (`com.apple/260.VPNShare`) hinzu, der:

1. den auf der Bridge ankommenden Verkehr in die VPN-Schnittstelle leitet (`pass in quick … route-to <vpn>`, was die eigene Regel der Internetfreigabe überstimmt),
2. ihn auf der VPN-Schnittstelle per NAT umsetzt (`nat on <vpn> … -> (<vpn>)`),
3. die TCP-MSS auf die MTU des VPNs begrenzt.

Die Optionen der Internetfreigabe werden mit `PlistBuddy` in `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` geschrieben, danach wird der Dienst neu gestartet. Beim ersten Mal wird deine Originaldatei in `/Library/Application Support/ShareVPN/` gesichert.

Die pf-Regel ist **temporär**: Sie verschwindet beim Neustart oder wenn sich das VPN neu verbindet. Öffne die App und klicke erneut auf **Apply**.

Die privilegierte Arbeit steckt in [`share-vpn.sh`](../share-vpn.sh) (auch von Hand nutzbar: `sudo bash share-vpn.sh status`).

## Kompatibilität

| VPN-Typ | Typische Schnittstelle | Status |
|---|---|---|
| IKEv2 | `ipsec0` | Getestet |
| L2TP | `ppp0` | Sollte funktionieren, ungetestet |
| WireGuard | `utunN` | Sollte funktionieren, ungetestet |
| OpenVPN | `utunN` | Sollte funktionieren, ungetestet |
| V2Box, Star VPN und ähnliche | `utunN` | Nur im VPN-/TUN-Modus, nicht im Proxy-Modus |

Getestet unter macOS 27 (Apple Silicon) mit WLAN-Quelle und USB-Ethernet-Ausgang. WLAN-Hotspot-Ausgang und die Schaltflächen Ausschalten/Wiederherstellen sind implementiert, aber weniger getestet. Fehlerberichte und Pull Requests sind willkommen.

## Einschränkungen und Hinweise

- **Temporäre Regel:** Nach einem Neustart oder einer VPN-Neuverbindung erneut anwenden.
- **Fällt das VPN aus, verlieren geteilte Geräte das Internet.** Ihr Verkehr wird nur ins VPN geleitet, deine echte IP wird also nicht preisgegeben.
- **Reine Proxy-Apps** (HTTP/SOCKS, ohne virtuelle Schnittstelle) lassen sich so nicht teilen.
- **Split Tunnel:** Die automatische Erkennung findet nur ein VPN, das die Standardroute trägt. Wähle die Schnittstelle stattdessen manuell aus der Liste.
- **Der NAT-Typ der PlayStation** wird wegen mehrerer NAT-Ebenen wahrscheinlich *Streng* (Typ 3) sein. Bei Langsamkeit stelle die MTU der Konsole manuell auf 1280.
- **Undokumentierte Einstellungen:** Die Konfigurationsdatei der Internetfreigabe ist keine öffentliche API; künftige macOS-Versionen können sie ändern. Nutze **Restore original settings**, wenn etwas seltsam aussieht.

## Deinstallation

1. Öffne die App und klicke auf **Restore original settings**.
2. Lösche `/Applications/Share VPN.app`.
3. Optionale Bereinigung:

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Sicherheit

Die App fragt nach deinem Administratorpasswort und führt `share-vpn.sh` über den Standard-Autorisierungsdialog von macOS als root aus. Das Skript liegt im App-Paket: Installiere die App als Administrator und lege sie nicht in einem Ordner ab, in den andere Programme schreiben können. Lies das Skript vor der Ausführung; es ist kurz.

## Lizenz

[MIT](../LICENSE). Keine Gewährleistung: Die App ändert Netzwerkeinstellungen des Systems – Nutzung auf eigenes Risiko.
