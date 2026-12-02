[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | **Français** | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN pour macOS

Partagez le **VPN** de votre Mac avec une **PlayStation**, d'autres ordinateurs branchés par câble réseau (LAN) ou le point d'accès Wi-Fi du Mac lui-même, depuis une petite application.

Le Partage Internet de macOS donne normalement aux appareils connectés la connexion *physique* du Mac : ils contournent donc le VPN. Share VPN redirige ces appareils vers l'interface VPN du Mac, et peut aussi configurer le Partage Internet lui-même (source et sorties) pour que vous n'ayez plus à fouiller dans les Réglages Système.

- Interface en anglais et en persan (avec mise en page de droite à gauche)
- Choix de la **connexion physique** (Wi-Fi, iPhone USB, Ethernet)
- Trafic partagé via le **VPN** (détecté automatiquement ou interface choisie) ou **en direct**
- Choix des **sorties** : adaptateurs Ethernet/USB LAN et point d'accès Wi-Fi du Mac
- **Désactivation** et **Restauration des réglages d'origine** en un clic (une sauvegarde de vos réglages de Partage Internet est conservée)
- Fonctionne avec tout VPN qui crée une interface virtuelle : IKEv2, L2TP, WireGuard, OpenVPN (voir le tableau de compatibilité ci-dessous)

## Installation

1. Téléchargez `Share-VPN-<version>.zip` depuis la [dernière version](https://github.com/plaipa/mac-vpn-share/releases/latest) et décompressez-le.
2. Glissez **Share VPN.app** dans `/Applications`.
3. La première fois, macOS signale un développeur non identifié (l'app est signée ad hoc, non notariée). Faites **clic droit sur l'app → Ouvrir → Ouvrir**, ou exécutez :

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

Nécessite macOS 14 ou plus récent (Apple Silicon et Intel).

### Compiler depuis les sources

Il vous faut les Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # compile pour votre Mac et installe dans /Applications
bash build-release.sh    # build universel + zip dans dist/
```

## Utilisation

1. **Connectez votre VPN** sur le Mac (il doit faire passer tout le trafic Internet).
2. Ouvrez **Share VPN**.
3. Choisissez la **Physical connection** (connexion physique), par exemple Wi-Fi ou iPhone USB.
4. Réglez **Send shared traffic through** sur *VPN (auto-detect)*, une interface VPN précise ou *Direct*.
5. Cochez les **sorties** : l'adaptateur où est branchée votre PlayStation ou votre LAN, et/ou le **Mac Wi-Fi hotspot**.
6. Cliquez sur **Apply** et saisissez le mot de passe de votre Mac. Le Partage Internet redémarre, ce qui l'interrompt quelques secondes.
7. Sur la PlayStation : branchez le câble et réglez le réseau sur **automatique (DHCP)**.

### Point d'accès Wi-Fi

Le Wi-Fi du Mac ne peut pas être à la fois la source Internet et un point d'accès. Pour utiliser le point d'accès, mettez la connexion physique sur **iPhone USB** (câble) ou **Ethernet**. Définissez une seule fois le nom et le mot de passe du point d'accès dans *System Settings → General → Sharing → Internet Sharing* ; l'app les conserve et ne fait que l'activer ou le désactiver.

## Fonctionnement

Le Partage Internet crée un pont (`bridge100`) et fait du NAT de ses clients via l'interface physique, en les y forçant avec une règle pf (`rtable 11`). C'est pourquoi ils contournent le VPN. Share VPN ajoute un petit anchor pf (`com.apple/260.VPNShare`) qui :

1. route le trafic arrivant sur le pont vers l'interface VPN (`pass in quick … route-to <vpn>`, qui prend le pas sur la règle propre au Partage Internet),
2. lui applique le NAT sur l'interface VPN (`nat on <vpn> … -> (<vpn>)`),
3. limite le MSS TCP au MTU du VPN.

Les options du Partage Internet sont écrites avec `PlistBuddy` dans `/Library/Preferences/SystemConfiguration/com.apple.nat.plist`, puis le service est redémarré. La première fois, votre fichier d'origine est sauvegardé dans `/Library/Application Support/ShareVPN/`.

La règle pf est **temporaire** : elle disparaît au redémarrage ou à la reconnexion du VPN. Ouvrez l'app et cliquez de nouveau sur **Apply**.

Le travail privilégié se trouve dans [`share-vpn.sh`](../share-vpn.sh) (utilisable aussi à la main : `sudo bash share-vpn.sh status`).

## Compatibilité

| Type de VPN | Interface habituelle | État |
|---|---|---|
| IKEv2 | `ipsec0` | Testé |
| L2TP | `ppp0` | Devrait fonctionner, non testé |
| WireGuard | `utunN` | Devrait fonctionner, non testé |
| OpenVPN | `utunN` | Devrait fonctionner, non testé |
| V2Box, Star VPN et similaires | `utunN` | Uniquement en mode VPN/TUN, pas en mode proxy |

Testé sur macOS 27 (Apple Silicon) avec une source Wi-Fi et une sortie Ethernet USB. La sortie point d'accès Wi-Fi et les boutons Désactiver/Restaurer sont implémentés mais moins testés. Rapports de bugs et pull requests bienvenus.

## Limites et remarques

- **Règle temporaire :** réappliquez-la après un redémarrage ou une reconnexion du VPN.
- **Si le VPN tombe, les appareils partagés perdent Internet.** Leur trafic n'est routé que vers le VPN : votre vraie IP n'est donc jamais exposée.
- **Les apps uniquement proxy** (HTTP/SOCKS, sans interface virtuelle) ne peuvent pas être partagées ainsi.
- **Split tunnel :** la détection automatique ne trouve que le VPN qui porte la route par défaut. Choisissez plutôt l'interface manuellement dans la liste.
- **Le type de NAT de la PlayStation** sera probablement *Strict* (Type 3) à cause des plusieurs couches de NAT. Si c'est lent, réglez le MTU de la console sur 1280.
- **Réglages non documentés :** le fichier de configuration du Partage Internet n'est pas une API publique ; les futures versions de macOS peuvent le modifier. Utilisez **Restore original settings** si quelque chose semble anormal.

## Désinstallation

1. Ouvrez l'app et cliquez sur **Restore original settings**.
2. Supprimez `/Applications/Share VPN.app`.
3. Nettoyage facultatif :

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Sécurité

L'app demande votre mot de passe administrateur et exécute `share-vpn.sh` en root via la boîte de dialogue d'autorisation standard de macOS. Le script se trouve dans le paquet de l'app : installez l'app en tant qu'administrateur et ne la laissez pas dans un dossier où d'autres programmes peuvent écrire. Lisez le script avant de l'exécuter ; il est court.

## Licence

[MIT](../LICENSE). Aucune garantie : l'app modifie des réglages réseau du système, utilisez-la à vos risques.
