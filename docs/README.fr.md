[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | **Français** | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

**⬇ [Télécharger pour macOS (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN pour macOS

Faites passer les appareils qui utilisent le **Partage Internet** de votre Mac, comme une **PlayStation**, d'autres ordinateurs branchés par câble réseau (LAN) ou le point d'accès Wi-Fi du Mac lui-même, par le **VPN** du Mac.

Le Partage Internet de macOS donne normalement aux appareils connectés la connexion *physique* du Mac : ils contournent donc le VPN. Share VPN redirige ces appareils vers l'interface VPN du Mac.

- Interface en anglais et en persan (avec mise en page de droite à gauche)
- Détecte automatiquement l'interface VPN, ou vous en choisissez une, ou vous envoyez le trafic partagé **en direct**
- Affiche la source et les sorties actuelles du Partage Internet (réglées dans Réglages Système)
- Un clic pour appliquer ou retirer le routage VPN
- Fonctionne avec tout VPN qui crée une interface virtuelle : IKEv2, L2TP, WireGuard, OpenVPN (voir le tableau ci-dessous)

## Tutoriel vidéo

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [Regardez le guide d'installation de 90 secondes (en anglais, sous-titré)](https://youtu.be/yGxkIfRAlWg)

## Installation

1. Ouvrez la [dernière version](https://github.com/plaipa/mac-vpn-share/releases/latest), descendez jusqu'à **Assets** et téléchargez `Share-VPN-<version>.dmg` (un `.zip` est aussi disponible).
2. Ouvrez l'image disque et glissez **Share VPN.app** sur le dossier **Applications** affiché à côté.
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
2. Dans *System Settings → General → Sharing → Internet Sharing*, activez le partage et choisissez la **source** (par exemple Wi-Fi ou iPhone USB) et les **sorties** (l'adaptateur où est branchée votre PlayStation ou votre LAN, et/ou le point d'accès Wi-Fi).
3. Ouvrez **Share VPN** et réglez **Send shared traffic through** sur *VPN (auto-detect)*, une interface VPN précise ou *Direct*.
4. Cliquez sur **Apply** et saisissez le mot de passe de votre Mac.
5. Sur la PlayStation : branchez le câble et réglez le réseau sur **automatique (DHCP)**.

Cliquez de nouveau sur **Apply** après un redémarrage, une reconnexion du VPN ou une modification du Partage Internet. **Remove VPN routing** remet les appareils partagés sur la connexion directe.

### Point d'accès Wi-Fi

Si vous activez le point d'accès Wi-Fi du Mac dans Réglages Système, ses appareils utilisent le même pont et passent aussi par le VPN. Le Wi-Fi du Mac ne peut pas être à la fois la source Internet et un point d'accès : utilisez **iPhone USB** (câble) ou **Ethernet** comme source.

### Pourquoi l'app ne peut-elle pas changer la source et les sorties ?

macOS ne permet pas aux apps de démarrer ou de redémarrer le service de Partage Internet (protection de l'intégrité du système), donc seul Réglages Système peut le contrôler. Share VPN affiche ce que vous y réglez et ne gère que le routage VPN.

## Fonctionnement

Le Partage Internet crée un pont (`bridge100`) et fait du NAT de ses clients via l'interface physique, en les y forçant avec une règle pf (`rtable 11`). C'est pourquoi ils contournent le VPN. Share VPN ajoute un petit anchor pf (`com.apple/260.VPNShare`) qui :

1. route le trafic arrivant sur le pont vers l'interface VPN (`pass in quick … route-to <vpn>`, qui prend le pas sur la règle propre au Partage Internet),
2. lui applique le NAT sur l'interface VPN (`nat on <vpn> … -> (<vpn>)`),
3. limite le MSS TCP au MTU du VPN.

L'app ne modifie jamais vos réglages de Partage Internet ; elle les lit seulement pour trouver le bon pont. La règle est **temporaire** : elle disparaît au redémarrage ou à la reconnexion du VPN. Ouvrez l'app et cliquez de nouveau sur **Apply**.

Le travail privilégié se trouve dans [`share-vpn.sh`](../share-vpn.sh) (utilisable aussi à la main : `sudo bash share-vpn.sh status`).

## Compatibilité

| Type de VPN | Interface habituelle | État |
|---|---|---|
| IKEv2 | `ipsec0` | Testé |
| L2TP | `ppp0` | Devrait fonctionner, non testé |
| WireGuard | `utunN` | Devrait fonctionner, non testé |
| OpenVPN | `utunN` | Devrait fonctionner, non testé |
| V2Box, Star VPN et similaires | `utunN` | Uniquement en mode VPN/TUN, pas en mode proxy |

Testé sur macOS 27 (Apple Silicon) avec une source Wi-Fi et une sortie Ethernet USB. Le fonctionnement des appareils connectés au point d'accès Wi-Fi du Mac a aussi été confirmé. Rapports de bugs et pull requests bienvenus.

## Limites et remarques

- **Règle temporaire :** réappliquez-la après un redémarrage ou une reconnexion du VPN.
- **Si le VPN tombe, les appareils partagés devraient perdre Internet.** Leur trafic n'est routé que vers l'interface VPN et ne devrait pas retomber sur votre vraie connexion, mais ce n'est pas vérifié dans tous les cas. Ne comptez pas dessus comme kill switch.
- **Les apps uniquement proxy** (HTTP/SOCKS, sans interface virtuelle) ne peuvent pas être partagées ainsi.
- **Split tunnel :** la détection automatique ne trouve que le VPN qui porte la route par défaut. Choisissez plutôt l'interface manuellement dans la liste.
- **Le type de NAT de la PlayStation** sera probablement *Strict* (Type 3) à cause des plusieurs couches de NAT. Si c'est lent, réglez le MTU de la console sur 1280.
- **Le Partage Internet se règle dans Réglages Système :** sur le macOS actuel, l'app ne peut pas changer sa source ni ses sorties, et son fichier de configuration n'est pas une API publique. L'app ne fait que le lire.

## Désinstallation

1. Ouvrez l'app et cliquez sur **Remove VPN routing**.
2. Supprimez `/Applications/Share VPN.app`.
3. Nettoyage facultatif (la règle disparaît de toute façon au redémarrage ; les anciennes versions gardaient aussi une sauvegarde des réglages) :

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Sécurité

L'app demande votre mot de passe administrateur et exécute `share-vpn.sh` en root via la boîte de dialogue d'autorisation standard de macOS. Le script se trouve dans le paquet de l'app : installez l'app en tant qu'administrateur et ne la laissez pas dans un dossier où d'autres programmes peuvent écrire. Lisez le script avant de l'exécuter ; il est court.

## Mentions légales et confidentialité

- **Aucune collecte de données :** l'app n'a ni code réseau ni outil d'analyse. Elle modifie et lit seulement les réglages réseau de votre Mac.
- **Votre responsabilité :** l'utilisation d'un VPN et le partage d'une connexion avec d'autres appareils peuvent être limités par la loi, par les conditions de votre fournisseur de VPN ou par les règles de votre réseau dans certains pays et réseaux. Ce projet ne fournit pas de service VPN ; il partage seulement une connexion VPN que vous avez déjà. Vous êtes responsable du respect des règles qui vous concernent.
- **Marques :** PlayStation est une marque de Sony Interactive Entertainment Inc. ; macOS, Mac, iPhone et Apple sont des marques d'Apple Inc. ; WireGuard est une marque déposée de Jason A. Donenfeld ; OpenVPN est une marque déposée d'OpenVPN Inc. Elles ne servent qu'à décrire la compatibilité. Ce projet est indépendant et n'est ni affilié à ces sociétés ni approuvé par elles.

## Licence

[MIT](../LICENSE). Aucune garantie : l'app modifie des réglages réseau du système, utilisez-la à vos risques.
