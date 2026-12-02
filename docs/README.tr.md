[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | **Türkçe**

**⬇ [macOS için indir (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# macOS için Share VPN

Mac'inizin **İnternet Paylaşımı**'nı kullanan cihazları, örneğin bir **PlayStation**'ı, ağ kablosuyla (LAN) bağlı diğer bilgisayarları veya Mac'in kendi Wi-Fi erişim noktasını, Mac'in **VPN**'i üzerinden geçirin.

macOS'in İnternet Paylaşımı normalde bağlı cihazlara Mac'in *fiziksel* bağlantısını verir, bu yüzden cihazlar VPN'i atlar. Share VPN bu cihazların trafiğini Mac'in VPN arayüzüne yönlendirir.

- İngilizce ve Farsça arayüz (sağdan sola düzenle)
- VPN arayüzünü otomatik algılar, siz seçersiniz ya da paylaşılan trafiği **doğrudan** gönderirsiniz
- Mevcut İnternet Paylaşımı kaynağını ve çıkışlarını gösterir (Sistem Ayarları'nda ayarlanır)
- VPN yönlendirmesini uygulamak veya kaldırmak için tek tık
- Sanal arayüz oluşturan her VPN ile çalışır: IKEv2, L2TP, WireGuard, OpenVPN (aşağıdaki tabloya bakın)

## Video eğitimi

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [90 saniyelik kurulum videosunu izleyin (İngilizce, altyazılı)](https://youtu.be/yGxkIfRAlWg)

## Kurulum

1. [Son sürümü](https://github.com/plaipa/mac-vpn-share/releases/latest) açın, **Assets** bölümüne inin ve `Share-VPN-<version>.dmg` dosyasını indirin (bir `.zip` de var).
2. Disk görüntüsünü açın ve **Share VPN.app**'i yanında görünen **Applications** klasörüne sürükleyin.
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
2. *System Settings → General → Sharing → Internet Sharing* içinde paylaşımı açın ve **kaynağı** (örneğin Wi-Fi veya iPhone USB) ile **çıkışları** (PlayStation'ınızın veya LAN'ınızın takılı olduğu adaptör ve/veya Wi-Fi erişim noktası) seçin.
3. **Share VPN**'i açın ve **Send shared traffic through** ayarını *VPN (auto-detect)*, belirli bir VPN arayüzü veya *Direct* yapın.
4. **Apply**'a basın ve Mac parolanızı girin.
5. PlayStation'da: kabloyu takın ve ağı **otomatik (DHCP)** yapın.

Yeniden başlatmadan, VPN yeniden bağlandıktan veya İnternet Paylaşımı'nı değiştirdikten sonra yeniden **Apply**'a basın. **Remove VPN routing** paylaşılan cihazları doğrudan bağlantıya döndürür.

### Wi-Fi erişim noktası

Mac'in Wi-Fi erişim noktasını Sistem Ayarları'nda açarsanız, cihazları aynı köprüyü kullanır ve onlar da VPN'den geçer. Mac'in Wi-Fi'ı aynı anda hem internet kaynağı hem de erişim noktası olamaz: kaynak olarak **iPhone USB** (kablo) veya **Ethernet** kullanın.

### Uygulama neden kaynağı ve çıkışları değiştiremiyor?

macOS, uygulamaların İnternet Paylaşımı servisini başlatmasına veya yeniden başlatmasına izin vermez (Sistem Bütünlüğü Koruması), bu yüzden onu yalnızca Sistem Ayarları kontrol edebilir. Share VPN orada ayarladığınızı gösterir ve yalnızca VPN yönlendirmesini yönetir.

## Nasıl çalışır

İnternet Paylaşımı bir köprü (`bridge100`) oluşturur ve istemcilerini fiziksel arayüz üzerinden NAT'lar; bunu bir pf kuralıyla (`rtable 11`) zorlar. VPN'i bu yüzden atlarlar. Share VPN küçük bir pf anchor'ı (`com.apple/260.VPNShare`) ekler:

1. Köprüye gelen trafiği VPN arayüzüne yönlendirir (`pass in quick … route-to <vpn>`; İnternet Paylaşımı'nın kendi kuralını geçersiz kılar),
2. VPN arayüzünde NAT uygular (`nat on <vpn> … -> (<vpn>)`),
3. TCP MSS değerini VPN'in MTU'suna göre sınırlar.

Uygulama İnternet Paylaşımı ayarlarınızı asla düzenlemez; doğru köprüyü bulmak için yalnızca okur. Kural **geçicidir**: yeniden başlatmada veya VPN yeniden bağlandığında kaybolur. Uygulamayı açıp yeniden **Apply**'a basın.

Yetki gerektiren işler [`share-vpn.sh`](../share-vpn.sh) içindedir (elle de kullanılabilir: `sudo bash share-vpn.sh status`).

## Uyumluluk

| VPN türü | Tipik arayüz | Durum |
|---|---|---|
| IKEv2 | `ipsec0` | Test edildi |
| L2TP | `ppp0` | Çalışması beklenir, test edilmedi |
| WireGuard | `utunN` | Çalışması beklenir, test edilmedi |
| OpenVPN | `utunN` | Çalışması beklenir, test edilmedi |
| V2Box, Star VPN ve benzerleri | `utunN` | Yalnızca VPN/TUN modunda, proxy modunda değil |

macOS 27'de (Apple Silicon) Wi-Fi kaynağı ve USB Ethernet çıkışıyla test edildi. Mac'in Wi-Fi erişim noktasına bağlı cihazların da çalıştığı doğrulandı. Hata bildirimleri ve pull request'ler memnuniyetle karşılanır.

## Sınırlamalar ve notlar

- **Geçici kural:** Yeniden başlatma veya VPN yeniden bağlanmasından sonra tekrar uygulayın.
- **VPN düşerse paylaşılan cihazların interneti kesilmelidir.** Trafikleri yalnızca VPN arayüzüne yönlendirilir ve gerçek bağlantınıza düşmemesi gerekir, ancak bu her durumda doğrulanmadı. Bir kill switch olarak buna güvenmeyin.
- **Yalnızca proxy kullanan uygulamalar** (HTTP/SOCKS, sanal arayüz yok) bu yöntemle paylaşılamaz.
- **Split tunnel:** Otomatik algılama yalnızca varsayılan rotayı taşıyan VPN'i bulur. Bunun yerine arayüzü listeden elle seçin.
- **PlayStation NAT türü**, birden çok NAT katmanı yüzünden büyük olasılıkla *Katı* (Tip 3) olur. Yavaşsa konsolun MTU değerini elle 1280 yapın.
- **İnternet Paylaşımı Sistem Ayarları'nda ayarlanır:** Güncel macOS'te uygulama kaynağını veya çıkışlarını değiştiremez ve yapılandırma dosyası herkese açık bir API değildir. Uygulama onu yalnızca okur.

## Kaldırma

1. Uygulamayı açın ve **Remove VPN routing**'e basın.
2. `/Applications/Share VPN.app`'i silin.
3. İsteğe bağlı temizlik (kural yeniden başlatmada zaten kaybolur; eski sürümler ayarların yedeğini de tutuyordu):

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Güvenlik

Uygulama yönetici parolanızı ister ve macOS'in standart yetkilendirme penceresi üzerinden `share-vpn.sh`'i root olarak çalıştırır. Betik uygulama paketinin içindedir: uygulamayı yönetici olarak kurun ve diğer programların yazabildiği bir klasörde tutmayın. Çalıştırmadan önce betiği okuyun; kısadır.

## Yasal bilgiler ve gizlilik

- **Veri toplanmaz:** Uygulamada ağ kodu veya analiz yoktur. Yalnızca Mac'inizin ağ ayarlarını değiştirir ve okur.
- **Sorumluluk size aittir:** Bazı ülkelerde ve ağlarda VPN kullanmak ve bağlantıyı diğer cihazlarla paylaşmak yasalar, VPN sağlayıcınızın şartları veya ağ kuralları tarafından kısıtlanmış olabilir. Bu proje bir VPN hizmeti sunmaz; yalnızca sizde zaten bulunan bir VPN bağlantısını paylaşır. Size uygulanan kurallara uymak sizin sorumluluğunuzdadır.
- **Ticari markalar:** PlayStation, Sony Interactive Entertainment Inc.'in ticari markasıdır; macOS, Mac, iPhone ve Apple, Apple Inc.'in ticari markalarıdır; WireGuard, Jason A. Donenfeld'in tescilli ticari markası, OpenVPN ise OpenVPN Inc.'in tescilli ticari markasıdır. Yalnızca uyumluluğu anlatmak için kullanılmıştır. Bu proje bağımsızdır ve onlarla bağlantılı veya onlar tarafından onaylanmış değildir.

## Lisans

[MIT](../LICENSE). Garanti yoktur: sistemin ağ ayarlarını değiştirir, sorumluluk size aittir.
