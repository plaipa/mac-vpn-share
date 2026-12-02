[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | **Türkçe**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# macOS için Share VPN

Mac'inizin **VPN**'ini küçük bir uygulamayla bir **PlayStation**, ağ kablosuyla (LAN) bağlı diğer bilgisayarlar veya Mac'in kendi Wi-Fi erişim noktasıyla paylaşın.

macOS'in İnternet Paylaşımı normalde bağlı cihazlara Mac'in *fiziksel* bağlantısını verir, bu yüzden cihazlar VPN'i atlar. Share VPN bu cihazların trafiğini Mac'in VPN arayüzüne yönlendirir ve ayrıca İnternet Paylaşımı'nın kendisini (kaynak ve çıkışlar) de ayarlayabilir; böylece Sistem Ayarları'nda aramanız gerekmez.

- İngilizce ve Farsça arayüz (sağdan sola düzenle)
- **Fiziksel bağlantıyı** seçin (Wi-Fi, iPhone USB, Ethernet)
- Paylaşılan trafiği **VPN** (otomatik algılanan veya seçtiğiniz arayüz) üzerinden ya da **doğrudan** gönderin
- **Çıkışları** seçin: Ethernet / USB LAN adaptörleri ve Mac'in Wi-Fi erişim noktası
- Tek tıkla **Kapat** ve **Özgün ayarları geri yükle** (İnternet Paylaşımı ayarlarınızın yedeği tutulur)
- Sanal arayüz oluşturan her VPN ile çalışır: IKEv2, L2TP, WireGuard, OpenVPN (aşağıdaki uyumluluk tablosuna bakın)

## Kurulum

1. [Son sürümden](https://github.com/plaipa/mac-vpn-share/releases/latest) `Share-VPN-<version>.zip` dosyasını indirip açın.
2. **Share VPN.app**'i `/Applications` klasörüne sürükleyin.
3. İlk açılışta macOS kimliği belirsiz geliştirici uyarısı verir (uygulama ad hoc imzalıdır, noter onaylı değildir). **Uygulamaya sağ tıklayın → Aç → Aç** deyin veya şunu çalıştırın:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

macOS 14 veya üstü gerekir (Apple Silicon ve Intel).

### Kaynaktan derleme

Xcode Command Line Tools gerekir (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # Mac'iniz için derler ve /Applications içine kurar
bash build-release.sh    # evrensel derleme + dist/ içinde zip
```

## Kullanım

1. Mac'te **VPN'inizi bağlayın** (tüm internet trafiğini taşımalıdır).
2. **Share VPN**'i açın.
3. **Physical connection** (fiziksel bağlantı) seçin, örneğin Wi-Fi veya iPhone USB.
4. **Send shared traffic through** ayarını *VPN (auto-detect)*, belirli bir VPN arayüzü veya *Direct* yapın.
5. **Çıkışları** işaretleyin: PlayStation'ınızın veya LAN'ınızın takılı olduğu adaptör ve/veya **Mac Wi-Fi hotspot**.
6. **Apply**'a basın ve Mac parolanızı girin. İnternet Paylaşımı yeniden başlar ve birkaç saniye kesilir.
7. PlayStation'da: kabloyu takın ve ağı **otomatik (DHCP)** yapın.

### Wi-Fi erişim noktası

Mac'in Wi-Fi'ı aynı anda hem internet kaynağı hem de erişim noktası olamaz. Erişim noktasını kullanmak için fiziksel bağlantıyı **iPhone USB** (kablo) veya **Ethernet** yapın. Erişim noktasının adını ve parolasını bir kez *System Settings → General → Sharing → Internet Sharing* içinde ayarlayın; uygulama bunları korur ve yalnızca erişim noktasını açıp kapatır.

## Nasıl çalışır

İnternet Paylaşımı bir köprü (`bridge100`) oluşturur ve istemcilerini fiziksel arayüz üzerinden NAT'lar; bunu bir pf kuralıyla (`rtable 11`) zorlar. VPN'i bu yüzden atlarlar. Share VPN küçük bir pf anchor'ı (`com.apple/260.VPNShare`) ekler:

1. Köprüye gelen trafiği VPN arayüzüne yönlendirir (`pass in quick … route-to <vpn>`; İnternet Paylaşımı'nın kendi kuralını geçersiz kılar),
2. VPN arayüzünde NAT uygular (`nat on <vpn> … -> (<vpn>)`),
3. TCP MSS değerini VPN'in MTU'suna göre sınırlar.

İnternet Paylaşımı seçenekleri `PlistBuddy` ile `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` dosyasına yazılır, ardından servis yeniden başlatılır. İlk seferde özgün dosyanız `/Library/Application Support/ShareVPN/` içine yedeklenir.

pf kuralı **geçicidir**: yeniden başlatmada veya VPN yeniden bağlandığında kaybolur. Uygulamayı açıp yeniden **Apply**'a basın.

Yetki gerektiren işler [`share-vpn.sh`](../share-vpn.sh) içindedir (elle de kullanılabilir: `sudo bash share-vpn.sh status`).

## Uyumluluk

| VPN türü | Tipik arayüz | Durum |
|---|---|---|
| IKEv2 | `ipsec0` | Test edildi |
| L2TP | `ppp0` | Çalışması beklenir, test edilmedi |
| WireGuard | `utunN` | Çalışması beklenir, test edilmedi |
| OpenVPN | `utunN` | Çalışması beklenir, test edilmedi |
| V2Box, Star VPN ve benzerleri | `utunN` | Yalnızca VPN/TUN modunda, proxy modunda değil |

macOS 27'de (Apple Silicon) Wi-Fi kaynağı ve USB Ethernet çıkışıyla test edildi. Wi-Fi erişim noktası çıkışı ve Kapat/Geri yükle düğmeleri uygulanmıştır ama daha az test edilmiştir. Hata bildirimleri ve pull request'ler memnuniyetle karşılanır.

## Sınırlamalar ve notlar

- **Geçici kural:** Yeniden başlatma veya VPN yeniden bağlanmasından sonra tekrar uygulayın.
- **VPN düşerse paylaşılan cihazların interneti kesilir.** Trafikleri yalnızca VPN'e yönlendirildiği için gerçek IP'niz açığa çıkmaz.
- **Yalnızca proxy kullanan uygulamalar** (HTTP/SOCKS, sanal arayüz yok) bu yöntemle paylaşılamaz.
- **Split tunnel:** Otomatik algılama yalnızca varsayılan rotayı taşıyan VPN'i bulur. Bunun yerine arayüzü listeden elle seçin.
- **PlayStation NAT türü**, birden çok NAT katmanı yüzünden büyük olasılıkla *Katı* (Tip 3) olur. Yavaşsa konsolun MTU değerini elle 1280 yapın.
- **Belgelenmemiş ayarlar:** İnternet Paylaşımı yapılandırma dosyası herkese açık bir API değildir; gelecekteki macOS sürümleri onu değiştirebilir. Bir şey ters görünürse **Restore original settings**'i kullanın.

## Kaldırma

1. Uygulamayı açın ve **Restore original settings**'e basın.
2. `/Applications/Share VPN.app`'i silin.
3. İsteğe bağlı temizlik:

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Güvenlik

Uygulama yönetici parolanızı ister ve macOS'in standart yetkilendirme penceresi üzerinden `share-vpn.sh`'i root olarak çalıştırır. Betik uygulama paketinin içindedir: uygulamayı yönetici olarak kurun ve diğer programların yazabildiği bir klasörde tutmayın. Çalıştırmadan önce betiği okuyun; kısadır.

## Lisans

[MIT](../LICENSE). Garanti yoktur: sistemin ağ ayarlarını değiştirir, sorumluluk size aittir.
