<div dir="rtl">

[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | **العربية** | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN لنظام macOS

شارك **VPN** الخاص بجهاز Mac مع **PlayStation** أو مع أجهزة أخرى موصولة بكابل الشبكة (LAN) أو مع نقطة اتصال Wi-Fi الخاصة بالـ Mac، عبر تطبيق صغير واحد.

عادةً تمنح ميزة «مشاركة الإنترنت» في macOS الأجهزة المتصلة اتصال الـ Mac *الفعلي*، فتتجاوز هذه الأجهزة الـ VPN. يوجّه Share VPN هذه الأجهزة إلى واجهة VPN في الـ Mac، ويستطيع أيضاً ضبط «مشاركة الإنترنت» نفسها (المصدر والمخارج) فلا تحتاج إلى البحث في إعدادات النظام.

- واجهة بالإنجليزية والفارسية (مع تخطيط من اليمين إلى اليسار)
- اختيار **الاتصال الفعلي** (Wi-Fi أو iPhone USB أو Ethernet)
- إرسال الحركة المشتركة عبر **VPN** (اكتشاف تلقائي أو واجهة محددة) أو **مباشرةً**
- اختيار **المخارج**: محولات Ethernet/USB LAN ونقطة اتصال Wi-Fi الخاصة بالـ Mac
- **إيقاف** و**استعادة الإعدادات الأصلية** بنقرة واحدة (يُحتفظ بنسخة احتياطية من إعدادات مشاركة الإنترنت لديك)
- يعمل مع أي VPN ينشئ واجهة افتراضية: IKEv2 وL2TP وWireGuard وOpenVPN (انظر جدول التوافق أدناه)

## التثبيت

1. نزّل `Share-VPN-<version>.zip` من [أحدث إصدار](https://github.com/plaipa/mac-vpn-share/releases/latest) وفُكّ ضغطه.
2. اسحب **Share VPN.app** إلى `/Applications`.
3. في أول تشغيل سيحذّرك macOS من مطوّر غير معرَّف (التطبيق موقَّع توقيعاً مؤقتاً وغير موثَّق). انقر **بزر الفأرة الأيمن على التطبيق ← Open ← Open**، أو نفّذ:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

يتطلب macOS 14 أو أحدث (Apple Silicon وIntel).

### البناء من المصدر

تحتاج إلى Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # يبني لجهازك ويثبّت في /Applications
bash build-release.sh    # بناء شامل (universal) + ملف zip في dist/
```

## الاستخدام

1. **اتصل بالـ VPN** على الـ Mac (يجب أن يحمل كل حركة الإنترنت).
2. افتح **Share VPN**.
3. اختر **Physical connection** (الاتصال الفعلي)، مثل Wi-Fi أو iPhone USB.
4. اضبط **Send shared traffic through** على *VPN (auto-detect)* أو واجهة VPN محددة أو *Direct*.
5. حدّد **المخارج**: المحوّل الموصول به PlayStation أو الـ LAN، و/أو **Mac Wi-Fi hotspot**.
6. اضغط **Apply** وأدخل كلمة مرور الـ Mac. تُعاد تشغيل مشاركة الإنترنت فتنقطع لثوانٍ.
7. على PlayStation: وصّل الكابل واضبط الشبكة على **تلقائي (DHCP)**.

### نقطة اتصال Wi-Fi

لا يمكن لـ Wi-Fi في الـ Mac أن يكون مصدر الإنترنت ونقطة اتصال في الوقت نفسه. لاستخدام نقطة الاتصال، اجعل الاتصال الفعلي **iPhone USB** (كابل) أو **Ethernet**. اضبط اسم نقطة الاتصال وكلمة مرورها مرة واحدة في *System Settings → General → Sharing → Internet Sharing*؛ يحتفظ التطبيق بهما ويقوم فقط بتشغيلها وإيقافها.

## كيف يعمل

تنشئ مشاركة الإنترنت جسراً (`bridge100`) وتجري NAT لعملائها عبر الواجهة الفعلية، وتفرض ذلك بقاعدة pf (`rtable 11`). لهذا يتجاوزون الـ VPN. يضيف Share VPN anchor صغيراً في pf (`com.apple/260.VPNShare`) يقوم بما يلي:

1. يوجّه الحركة الواصلة إلى الجسر نحو واجهة الـ VPN (`pass in quick … route-to <vpn>` وهي تتقدّم على قاعدة مشاركة الإنترنت نفسها)،
2. يطبّق عليها NAT على واجهة الـ VPN (`nat on <vpn> … -> (<vpn>)`)،
3. يحدّ من TCP MSS وفق MTU الخاص بالـ VPN.

تُكتب خيارات مشاركة الإنترنت بواسطة `PlistBuddy` في `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` ثم تُعاد تشغيل الخدمة. في المرة الأولى يُحفظ ملفك الأصلي في `/Library/Application Support/ShareVPN/`.

قاعدة pf **مؤقتة**: تختفي عند إعادة التشغيل أو عند إعادة اتصال الـ VPN. افتح التطبيق واضغط **Apply** مجدداً.

الأعمال ذات الصلاحيات الخاصة موجودة في [`share-vpn.sh`](../share-vpn.sh) (ويمكن استخدامه يدوياً أيضاً: `sudo bash share-vpn.sh status`).

## التوافق

| نوع VPN | الواجهة المعتادة | الحالة |
|---|---|---|
| IKEv2 | `ipsec0` | تمت التجربة |
| L2TP | `ppp0` | يُفترض أن يعمل، لم يُجرَّب |
| WireGuard | `utunN` | يُفترض أن يعمل، لم يُجرَّب |
| OpenVPN | `utunN` | يُفترض أن يعمل، لم يُجرَّب |
| V2Box وStar VPN وما شابههما | `utunN` | فقط في وضع VPN/TUN وليس وضع البروكسي |

جرى الاختبار على macOS 27 (Apple Silicon) بمصدر Wi-Fi ومخرج USB Ethernet. مخرج نقطة اتصال Wi-Fi وأزرار الإيقاف والاستعادة منفَّذة لكنها أقل اختباراً. نرحّب بالبلاغات وطلبات الدمج (pull requests).

## القيود وملاحظات

- **قاعدة مؤقتة:** أعد التطبيق بعد إعادة التشغيل أو إعادة اتصال الـ VPN.
- **إذا انقطع الـ VPN فسيفقد الجهاز المشارَك الإنترنت.** تُوجَّه حركته إلى الـ VPN فقط، فلا ينكشف عنوان IP الحقيقي.
- **التطبيقات التي تعمل ببروكسي فقط** (HTTP/SOCKS دون واجهة افتراضية) لا يمكن مشاركتها بهذه الطريقة.
- **Split tunnel:** الاكتشاف التلقائي يجد فقط الـ VPN الذي يحمل المسار الافتراضي. اختر الواجهة يدوياً من القائمة بدلاً من ذلك.
- **نوع NAT في PlayStation** سيكون غالباً *صارماً* (Type 3) بسبب تعدد طبقات NAT. إذا كان بطيئاً فاضبط MTU للجهاز يدوياً على 1280.
- **إعدادات غير موثَّقة:** ملف إعداد مشاركة الإنترنت ليس واجهة برمجية عامة وقد تغيّره إصدارات macOS المقبلة. استخدم **Restore original settings** إذا بدا شيء غير طبيعي.

## إزالة التثبيت

1. افتح التطبيق واضغط **Restore original settings**.
2. احذف `/Applications/Share VPN.app`.
3. تنظيف اختياري:

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## الأمان

يطلب التطبيق كلمة مرور المسؤول ويشغّل `share-vpn.sh` بصلاحية root عبر مربع التفويض القياسي في macOS. السكربت داخل حزمة التطبيق: ثبّت التطبيق بحساب مسؤول ولا تتركه في مجلد يمكن لبرامج أخرى الكتابة فيه. اقرأ السكربت قبل تشغيله؛ فهو قصير.

## الترخيص

[MIT](../LICENSE). بلا ضمان: يغيّر التطبيق إعدادات الشبكة في النظام، فاستخدمه على مسؤوليتك.

</div>
