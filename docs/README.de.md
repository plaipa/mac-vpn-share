[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | **Deutsch** | [Türkçe](README.tr.md)

**⬇ [Für macOS herunterladen (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN für macOS

Leite Geräte, die die **Internetfreigabe** deines Macs nutzen, etwa eine **PlayStation**, andere Computer am Netzwerkkabel (LAN) oder den WLAN-Hotspot des Macs, über das **VPN** des Macs.

Die Internetfreigabe von macOS gibt angeschlossenen Geräten normalerweise die *physische* Verbindung des Macs weiter, sodass sie das VPN umgehen. Share VPN leitet den Verkehr dieser Geräte in die VPN-Schnittstelle des Macs.

- Oberfläche auf Englisch und Persisch (mit Rechts-nach-links-Layout)
- Erkennt die VPN-Schnittstelle automatisch, du wählst eine aus, oder sendest den geteilten Verkehr **direkt**
- Zeigt Quelle und Ausgänge deiner aktuellen Internetfreigabe (in den Systemeinstellungen festgelegt)
- Ein Klick zum Anwenden oder Entfernen der VPN-Weiterleitung
- Funktioniert mit jedem VPN, das eine virtuelle Schnittstelle erzeugt: IKEv2, L2TP, WireGuard, OpenVPN (siehe Tabelle unten)

## Video-Anleitung

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [Sieh dir die 90-Sekunden-Anleitung an (Englisch, mit Untertiteln)](https://youtu.be/yGxkIfRAlWg)

## Installation

1. Öffne die [neueste Version](https://github.com/plaipa/mac-vpn-share/releases/latest), scrolle zu **Assets** und lade `Share-VPN-<version>.dmg` herunter (es gibt auch eine `.zip`).
2. Öffne das Disk-Image und ziehe **Share VPN.app** auf den daneben gezeigten Ordner **Applications**.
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
2. Schalte unter *System Settings → General → Sharing → Internet Sharing* die Freigabe ein und wähle die **Quelle** (z. B. WLAN oder iPhone USB) und die **Ausgänge** (den Adapter, an dem PlayStation oder LAN hängt, und/oder den WLAN-Hotspot).
3. Öffne **Share VPN** und stelle **Send shared traffic through** auf *VPN (auto-detect)*, eine bestimmte VPN-Schnittstelle oder *Direct*.
4. Klicke auf **Apply** und gib dein Mac-Passwort ein.
5. An der PlayStation: Kabel anschließen und das Netzwerk auf **automatisch (DHCP)** stellen.

Klicke nach einem Neustart, nach einer VPN-Neuverbindung oder nach einer Änderung der Internetfreigabe erneut auf **Apply**. **Remove VPN routing** schickt die geteilten Geräte zurück auf die direkte Verbindung.

### WLAN-Hotspot

Schaltest du den WLAN-Hotspot des Macs in den Systemeinstellungen ein, nutzen seine Geräte dieselbe Bridge und laufen ebenfalls über das VPN. Das WLAN des Macs kann nicht gleichzeitig Internetquelle und Hotspot sein: Nutze **iPhone USB** (Kabel) oder **Ethernet** als Quelle.

### Warum kann die App Quelle und Ausgänge nicht ändern?

macOS erlaubt Apps nicht, den Dienst der Internetfreigabe zu starten oder neu zu starten (System-Integritätsschutz), daher kann nur die Systemeinstellungen-App ihn steuern. Share VPN zeigt, was du dort einstellst, und verwaltet nur die VPN-Weiterleitung.

## So funktioniert es

Die Internetfreigabe erzeugt eine Bridge (`bridge100`) und führt für ihre Clients NAT über die physische Schnittstelle aus – erzwungen durch eine pf-Regel (`rtable 11`). Deshalb umgehen sie das VPN. Share VPN fügt einen kleinen pf-Anchor (`com.apple/260.VPNShare`) hinzu, der:

1. den auf der Bridge ankommenden Verkehr in die VPN-Schnittstelle leitet (`pass in quick … route-to <vpn>`, was die eigene Regel der Internetfreigabe überstimmt),
2. ihn auf der VPN-Schnittstelle per NAT umsetzt (`nat on <vpn> … -> (<vpn>)`),
3. die TCP-MSS auf die MTU des VPNs begrenzt.

Die App ändert deine Einstellungen der Internetfreigabe nie; sie liest sie nur, um die richtige Bridge zu finden. Die Regel ist **temporär**: Sie verschwindet beim Neustart oder wenn sich das VPN neu verbindet. Öffne die App und klicke erneut auf **Apply**.

Die privilegierte Arbeit steckt in [`share-vpn.sh`](../share-vpn.sh) (auch von Hand nutzbar: `sudo bash share-vpn.sh status`).

## Kompatibilität

| VPN-Typ | Typische Schnittstelle | Status |
|---|---|---|
| IKEv2 | `ipsec0` | Getestet |
| L2TP | `ppp0` | Sollte funktionieren, ungetestet |
| WireGuard | `utunN` | Sollte funktionieren, ungetestet |
| OpenVPN | `utunN` | Sollte funktionieren, ungetestet |
| V2Box, Star VPN und ähnliche | `utunN` | Nur im VPN-/TUN-Modus, nicht im Proxy-Modus |

Getestet unter macOS 27 (Apple Silicon) mit WLAN-Quelle und USB-Ethernet-Ausgang. Auch Geräte am WLAN-Hotspot des Macs funktionieren nachweislich. Fehlerberichte und Pull Requests sind willkommen.

## Einschränkungen und Hinweise

- **Temporäre Regel:** Nach einem Neustart oder einer VPN-Neuverbindung erneut anwenden.
- **Fällt das VPN aus, sollten geteilte Geräte das Internet verlieren.** Ihr Verkehr wird nur in die VPN-Schnittstelle geleitet und sollte nicht auf deine echte Verbindung zurückfallen, was aber nicht in jeder Situation überprüft ist. Verlass dich nicht darauf als Kill-Switch.
- **Reine Proxy-Apps** (HTTP/SOCKS, ohne virtuelle Schnittstelle) lassen sich so nicht teilen.
- **Split Tunnel:** Die automatische Erkennung findet nur ein VPN, das die Standardroute trägt. Wähle die Schnittstelle stattdessen manuell aus der Liste.
- **Der NAT-Typ der PlayStation** wird wegen mehrerer NAT-Ebenen wahrscheinlich *Streng* (Typ 3) sein. Bei Langsamkeit stelle die MTU der Konsole manuell auf 1280.
- **Die Internetfreigabe wird in den Systemeinstellungen festgelegt:** Unter dem aktuellen macOS kann die App ihre Quelle oder Ausgänge nicht ändern, und ihre Konfigurationsdatei ist keine öffentliche API. Die App liest sie nur.

## Deinstallation

1. Öffne die App und klicke auf **Remove VPN routing**.
2. Lösche `/Applications/Share VPN.app`.
3. Optionale Bereinigung (die Regel verschwindet beim Neustart ohnehin; ältere Versionen legten auch eine Sicherung der Einstellungen an):

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Sicherheit

Die App fragt nach deinem Administratorpasswort und führt `share-vpn.sh` über den Standard-Autorisierungsdialog von macOS als root aus. Das Skript liegt im App-Paket: Installiere die App als Administrator und lege sie nicht in einem Ordner ab, in den andere Programme schreiben können. Lies das Skript vor der Ausführung; es ist kurz.

## Rechtliches und Datenschutz

- **Keine Datenerhebung:** Die App hat weder Netzwerkcode noch Analyse. Sie ändert und liest nur die Netzwerkeinstellungen deines Macs.
- **Deine Verantwortung:** Die Nutzung eines VPNs und das Teilen einer Verbindung mit anderen Geräten kann in manchen Ländern und Netzwerken durch Gesetze, die Bedingungen deines VPN-Anbieters oder Netzwerkregeln eingeschränkt sein. Dieses Projekt bietet keinen VPN-Dienst an; es teilt nur eine VPN-Verbindung, die du bereits hast. Du bist selbst dafür verantwortlich, die für dich geltenden Regeln einzuhalten.
- **Marken:** PlayStation ist eine Marke von Sony Interactive Entertainment Inc.; macOS, Mac, iPhone und Apple sind Marken von Apple Inc.; WireGuard ist eine eingetragene Marke von Jason A. Donenfeld; OpenVPN ist eine eingetragene Marke von OpenVPN Inc. Sie werden nur zur Beschreibung der Kompatibilität verwendet. Dieses Projekt ist unabhängig und weder mit ihnen verbunden noch von ihnen unterstützt.

## Lizenz

[MIT](../LICENSE). Keine Gewährleistung: Die App ändert Netzwerkeinstellungen des Systems – Nutzung auf eigenes Risiko.
