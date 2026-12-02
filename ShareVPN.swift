import SwiftUI
import SystemConfiguration

// MARK: - Localization (English / Persian)

enum Lang: String, CaseIterable, Identifiable {
    case en, fa
    var id: String { rawValue }
    var label: String { self == .en ? "English" : "فارسی" }
}

private let strings: [String: (en: String, fa: String)] = [
    "title": ("Share VPN", "اشتراک VPN"),
    "subtitle": ("Send Internet Sharing devices (LAN, PlayStation, hotspot) through your Mac's VPN",
                 "عبور دادن دستگاه‌های اشتراک اینترنت (لن، پلی‌استیشن، هات‌اسپات) از VPN مک"),
    "tab_settings": ("Settings", "تنظیمات"),
    "tab_help": ("Help", "راهنما"),

    "status": ("Status", "وضعیت"),
    "vpn": ("VPN", "VPN"),
    "vpn_none": ("Not connected", "وصل نیست"),
    "sharing": ("Internet Sharing", "اشتراک اینترنت"),
    "sharing_off": ("Off", "خاموش"),
    "sharing_on": ("On", "روشن"),
    "routing": ("VPN routing", "مسیر VPN"),
    "routing_on": ("Active", "فعال"),
    "routing_off": ("Not active", "غیرفعال"),

    "sharing_box": ("Internet Sharing (set in System Settings)", "اشتراک اینترنت (در System Settings تنظیم می‌شود)"),
    "source": ("Internet source", "منبع اینترنت"),
    "shared_to": ("Shared to", "اشتراک با"),
    "hotspot": ("Wi-Fi hotspot", "هات‌اسپات وای‌فای"),
    "none": ("none", "هیچ‌کدام"),
    "unknown": ("not set", "تنظیم نشده"),
    "sharing_note": ("macOS protects Internet Sharing, so this app can't change its source or outputs. Change them in System Settings, then press Apply below.",
                     "macOS از Internet Sharing محافظت می‌کند و این اپ نمی‌تواند منبع یا خروجی‌هایش را عوض کند. آن‌ها را در System Settings تغییر دهید و بعد پایین «اعمال» را بزنید."),
    "hotspot_warn": ("The Wi-Fi hotspot can't work while Wi-Fi is the internet source. Use iPhone USB or Ethernet as the source.",
                     "وقتی منبع اینترنت وای‌فای است، هات‌اسپات کار نمی‌کند. منبع را روی iPhone USB یا اترنت بگذارید."),
    "open_settings": ("Open Sharing settings", "باز کردن تنظیمات اشتراک"),

    "route_box": ("VPN routing", "مسیر VPN"),
    "route": ("Send shared traffic through", "ترافیک اشتراکی از کجا برود"),
    "route_auto": ("VPN (auto-detect)", "VPN (تشخیص خودکار)"),
    "route_direct": ("Direct, without VPN", "مستقیم، بدون VPN"),
    "route_hint": ("Connect the VPN first. Press Apply again after a reboot, a VPN reconnect, or a change in Internet Sharing.",
                   "اول VPN را وصل کنید. بعد از ری‌استارت، وصل شدن دوباره VPN یا تغییر در اشتراک اینترنت دوباره «اعمال» را بزنید."),

    "apply": ("Apply", "اعمال"),
    "remove": ("Remove VPN routing", "حذف مسیر VPN"),
    "refresh": ("Refresh", "تازه‌سازی"),
    "working": ("Working… enter your Mac password when asked.",
                "در حال انجام… وقتی خواسته شد رمز مک را وارد کنید."),
    "cancelled": ("Cancelled.", "لغو شد."),

    // Results of the privileged helper (share-vpn.sh prints these in English; the app translates them)
    "msg_routed": ("Done: devices on %@ now go through %@.", "انجام شد: دستگاه‌های %@ حالا از %@ عبور می‌کنند."),
    "msg_direct": ("Done: shared devices use the direct connection (no VPN).",
                   "انجام شد: دستگاه‌های اشتراکی از اتصال مستقیم (بدون VPN) استفاده می‌کنند."),
    "msg_removed": ("Done: VPN routing removed. Shared devices use the direct connection again.",
                    "انجام شد: مسیر VPN حذف شد. دستگاه‌های اشتراکی دوباره از اتصال مستقیم استفاده می‌کنند."),
    "msg_no_vpn": ("No VPN detected. Connect the VPN first (it must carry all internet traffic), or choose Direct.",
                   "VPN پیدا نشد. اول VPN را وصل کنید (باید کل ترافیک اینترنت را از خودش رد کند) یا «مستقیم» را انتخاب کنید."),
    "msg_no_sharing": ("Internet Sharing is not running. Turn it on in System Settings > General > Sharing first.",
                       "اشتراک اینترنت روشن نیست. اول آن را در System Settings > General > Sharing روشن کنید."),
    "msg_no_script": ("share-vpn.sh was not found inside the app.", "فایل share-vpn.sh داخل اپ پیدا نشد."),

    // About
    "developer": ("Developer", "توسعه‌دهنده"),
    "download": ("Download latest version", "دانلود آخرین نسخه"),
    "github": ("GitHub", "گیت‌هاب"),
]

let developerName = "plaipa"
let projectURL = "https://github.com/plaipa/mac-vpn-share"
let downloadURL = "https://github.com/plaipa/mac-vpn-share/releases/latest"

/// Translates the helper script's known English messages; unknown text is shown as is.
func localizedResult(_ out: String, _ lang: Lang) -> String {
    if lang == .en { return out }
    return out.split(separator: "\n", omittingEmptySubsequences: false).map { raw -> String in
        let l = String(raw).trimmingCharacters(in: .whitespaces)
        if l.hasPrefix("OK: devices on ") {
            let parts = String(l.dropFirst("OK: devices on ".count)).components(separatedBy: " now exit through ")
            if parts.count == 2 {
                let vpn = parts[1].trimmingCharacters(in: CharacterSet(charactersIn: ". "))
                return String(format: tr("msg_routed", lang), parts[0], vpn)
            }
        }
        if l.hasPrefix("OK: shared devices use the direct") { return tr("msg_direct", lang) }
        if l.hasPrefix("OK: VPN routing removed") { return tr("msg_removed", lang) }
        if l.hasPrefix("WARN: no VPN detected") { return tr("msg_no_vpn", lang) }
        if l.hasPrefix("WARN: Internet Sharing is not running") { return tr("msg_no_sharing", lang) }
        return String(raw)
    }.joined(separator: "\n")
}

/// Forces a right-to-left base direction for every line, so Persian text that starts with a Latin word,
/// a number or a bullet doesn't get reordered. (U+200F = right-to-left mark)
func rtl(_ s: String) -> String {
    "\u{200F}" + s.replacingOccurrences(of: "\n", with: "\n\u{200F}")
}

func tr(_ key: String, _ lang: Lang) -> String {
    guard let v = strings[key] else { return key }
    return lang == .en ? v.en : rtl(v.fa)
}

// MARK: - Help text

struct HelpSection: Identifiable { let id = UUID(); let heading: String; let body: String }

func helpSections(_ lang: Lang) -> [HelpSection] {
    let raw = rawHelpSections(lang)
    return lang == .fa ? raw.map { HelpSection(heading: rtl($0.heading), body: rtl($0.body)) } : raw
}

private func rawHelpSections(_ lang: Lang) -> [HelpSection] {
    if lang == .fa {
        return [
            HelpSection(heading: "چه کار می‌کند؟",
                        body: "وقتی در مک Internet Sharing روشن است، دستگاه‌های وصل‌شده (پلی‌استیشن، کامپیوتر روی کابل شبکه، گوشی روی هات‌اسپات مک) اینترنت را مستقیم از اتصال فیزیکی مک می‌گیرند و از VPN رد نمی‌شوند. این اپ ترافیک آن‌ها را به رابط VPN مک هدایت می‌کند و روی آن NAT می‌زند."),
            HelpSection(heading: "طرز استفاده",
                        body: "۱. VPN را روی مک وصل کنید.\n۲. در System Settings › General › Sharing › Internet Sharing اشتراک را روشن کنید و منبع (مثلاً Wi-Fi یا iPhone USB) و خروجی‌ها (آداپتور شبکه یا هات‌اسپات) را انتخاب کنید.\n۳. در این اپ «ترافیک اشتراکی از کجا برود» را روی VPN (خودکار)، یک رابط مشخص یا مستقیم بگذارید.\n۴. «اعمال» را بزنید و رمز مک را وارد کنید.\n۵. پلی‌استیشن را با کابل وصل کنید و شبکه‌اش را روی «خودکار» (DHCP) بگذارید."),
            HelpSection(heading: "چرا اپ منبع و خروجی‌ها را عوض نمی‌کند؟",
                        body: "macOS اجازه نمی‌دهد برنامه‌ها سرویس Internet Sharing را خودشان ری‌استارت یا روشن کنند (محافظت SIP)، و فقط System Settings می‌تواند آن را کنترل کند. برای همین منبع و خروجی‌ها را آنجا تنظیم کنید؛ اپ آن‌ها را نشان می‌دهد و فقط مسیر VPN را مدیریت می‌کند."),
            HelpSection(heading: "هات‌اسپات وای‌فای مک",
                        body: "اگر هات‌اسپات را در System Settings روشن کنید، دستگاه‌هایش هم از همان بریج استفاده می‌کنند و از VPN رد می‌شوند (تست نشده). وای‌فای مک همزمان نمی‌تواند هم منبع اینترنت و هم هات‌اسپات باشد؛ منبع را روی iPhone USB (کابل) یا اترنت بگذارید."),
            HelpSection(heading: "با کدام پروتکل‌ها کار می‌کند؟",
                        body: "رابط VPN خودکار پیدا می‌شود (رابطی که مسیر پیش‌فرض اینترنت از آن می‌گذرد). IKEv2 (ipsec) تست شده. L2TP (ppp)، WireGuard و OpenVPN (utun) باید کار کنند ولی تست نشده‌اند. اپ‌های V2Box و Star VPN فقط در حالت VPN/TUN، نه حالت پروکسی. اگر VPN فقط بخشی از آدرس‌ها را بپوشاند (split tunnel) تشخیص خودکار کار نمی‌کند؛ رابط را دستی از لیست انتخاب کنید."),
            HelpSection(heading: "نکته‌ها",
                        body: "• مسیر VPN موقت است و با ری‌استارت مک یا قطع و وصل شدن VPN پاک می‌شود؛ دوباره «اعمال» را بزنید.\n• ترافیک اشتراکی فقط به رابط VPN هدایت می‌شود، پس با قطع VPN دستگاه‌ها باید اینترنتشان قطع شود و به اتصال واقعی برنگردند. این در همه شرایط تأیید نشده است؛ به‌عنوان kill switch روی آن حساب نکنید.\n• NAT پلی‌استیشن به خاطر چند لایه NAT احتمالاً «سخت» (Type 3) می‌شود.\n• اگر کند بود، MTU پلی‌استیشن را دستی روی ۱۲۸۰ بگذارید."),
            HelpSection(heading: "نکات حقوقی و حریم خصوصی",
                        body: "Share VPN سرویس VPN ارائه نمی‌دهد و هیچ داده‌ای جمع نمی‌کند: کد شبکه یا ابزار آمارگیری ندارد و فقط تنظیمات شبکه همین مک را عوض می‌کند. استفاده از VPN و اشتراک اتصال با دستگاه‌های دیگر ممکن است در برخی مکان‌ها طبق قانون، شرایط ارائه‌دهنده VPN یا قوانین شبکه محدود باشد و رعایت آن‌ها بر عهده شماست. بدون ضمانت و «همان‌طور که هست» ارائه می‌شود (لایسنس MIT). PlayStation، macOS، Apple، WireGuard و OpenVPN علامت تجاری صاحبان مربوط به خودشان هستند و این پروژه وابسته به آن‌ها یا تأییدشده توسط آن‌ها نیست."),
            HelpSection(heading: "درباره",
                        body: "توسعه‌دهنده: \(developerName)\nدانلود آخرین نسخه: \(downloadURL)\nسورس، راهنما به ۱۲ زبان و گزارش مشکل: \(projectURL)"),
        ]
    }
    return [
        HelpSection(heading: "What it does",
                    body: "With macOS Internet Sharing, connected devices (PlayStation, a computer on the cable, phones on the Mac's hotspot) get internet straight from the Mac's physical connection and skip the VPN. This app routes their traffic into the Mac's VPN interface and NATs it there."),
        HelpSection(heading: "How to use",
                    body: "1. Connect the VPN on the Mac.\n2. In System Settings › General › Sharing › Internet Sharing, turn sharing on and choose the source (e.g. Wi-Fi or iPhone USB) and the outputs (network adapter or hotspot).\n3. In this app, set \"Send shared traffic through\" to VPN (auto-detect), a specific interface, or Direct.\n4. Press Apply and enter your Mac password.\n5. Plug the PlayStation in by cable and set its network to automatic (DHCP)."),
        HelpSection(heading: "Why can't the app change the source and outputs?",
                    body: "macOS doesn't let apps restart or start the Internet Sharing service (System Integrity Protection); only System Settings can control it. So set the source and outputs there; the app shows them and manages only the VPN routing."),
        HelpSection(heading: "Mac Wi-Fi hotspot",
                    body: "If you turn the hotspot on in System Settings, its devices use the same bridge and are routed through the VPN too (not tested). The Mac's Wi-Fi can't be the internet source and a hotspot at the same time; use iPhone USB (cable) or Ethernet as the source."),
        HelpSection(heading: "Which protocols work?",
                    body: "The VPN interface is detected automatically (the one carrying the default route). IKEv2 (ipsec) is tested. L2TP (ppp), WireGuard and OpenVPN (utun) should work but are untested. V2Box and Star VPN only in VPN/TUN mode, not proxy mode. If the VPN covers only some addresses (split tunnel) auto-detect won't find it; pick the interface from the list instead."),
        HelpSection(heading: "Notes",
                    body: "• The VPN routing is temporary: it disappears on reboot or when the VPN reconnects. Press Apply again.\n• Shared traffic is routed only into the VPN interface, so if the VPN drops the devices should lose internet instead of falling back to your real connection. This is not verified in every situation: don't rely on it as a kill switch.\n• The PlayStation's NAT type will likely be \"Strict\" (Type 3) because of several NAT layers.\n• If it is slow, set the PlayStation's MTU manually to 1280."),
        HelpSection(heading: "Legal and privacy",
                    body: "Share VPN does not provide a VPN service and collects no data: it has no network code and no analytics. It only changes network settings on this Mac. VPN use, and sharing a connection with other devices, may be restricted by law, by your VPN provider's terms or by your network's rules in some places; you are responsible for complying with them. Provided as is, without warranty (MIT license). PlayStation, macOS, Apple, WireGuard and OpenVPN are trademarks of their respective owners; this project is not affiliated with or endorsed by them."),
        HelpSection(heading: "About",
                    body: "Developer: \(developerName)\nDownload the latest version: \(downloadURL)\nSource code, guides in 12 languages and bug reports: \(projectURL)"),
    ]
}

// MARK: - System helpers

func runProcess(_ path: String, _ args: [String]) -> (Int32, String) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: path)
    p.arguments = args
    let pipe = Pipe()
    p.standardOutput = pipe
    p.standardError = pipe
    do { try p.run() } catch { return (-1, "\(error)") }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    return (p.terminationStatus, String(decoding: data, as: UTF8.self))
}

struct NetService: Identifiable, Hashable {
    let id: String      // service UUID
    let name: String
    let dev: String     // en0, en23...
    let isWiFi: Bool
}

struct Snapshot {
    var services: [NetService] = []
    var vpnCandidates: [String] = []
    var detectedVPN: String?
    var bridge: String?
    var ruleVPN: String?
    var natServiceID: String?
    var natDevices: [String] = []
    var natAirPort = false
    var natEnabled = false
}

struct IfInfo {
    var inet: String?          // first IPv4 address, nil if none
    var members: [String] = [] // bridge members
}

func parseIfconfig() -> [String: IfInfo] {
    let (_, out) = runProcess("/sbin/ifconfig", [])
    var result: [String: IfInfo] = [:]
    var current: String?
    for line in out.split(separator: "\n", omittingEmptySubsequences: false) {
        if let first = line.first, first != "\t", first != " ", let colon = line.firstIndex(of: ":") {
            current = String(line[line.startIndex..<colon])
            result[current!] = IfInfo()
        } else if let name = current {
            let t = line.trimmingCharacters(in: .whitespaces)
            let parts = t.split(separator: " ")
            if t.hasPrefix("inet "), parts.count > 1, result[name]?.inet == nil {
                result[name]?.inet = String(parts[1])
            } else if t.hasPrefix("member: "), parts.count > 1 {
                result[name]?.members.append(String(parts[1]))
            }
        }
    }
    return result
}

func takeSnapshot() -> Snapshot {
    var s = Snapshot()
    let ifs = parseIfconfig()

    s.vpnCandidates = ifs.compactMap { (k, v) -> String? in
        guard v.inet != nil else { return nil }
        return ["ipsec", "ppp", "utun", "gif", "tun", "tap"].contains(where: { k.hasPrefix($0) }) ? k : nil
    }.sorted()

    let (_, rt) = runProcess("/sbin/route", ["-n", "get", "8.8.8.8"])
    for line in rt.split(separator: "\n") {
        let t = line.trimmingCharacters(in: .whitespaces)
        if t.hasPrefix("interface:") {
            let name = t.replacingOccurrences(of: "interface:", with: "").trimmingCharacters(in: .whitespaces)
            if s.vpnCandidates.contains(name) { s.detectedVPN = name }
        }
    }

    // Read the Internet Sharing config first: the sharing bridge is the one that has its devices as members
    // (this avoids mistaking a VM bridge for it).
    if let root = NSDictionary(contentsOfFile: "/Library/Preferences/SystemConfiguration/com.apple.nat.plist") as? [String: Any],
       let nat = root["NAT"] as? [String: Any] {
        s.natEnabled = (nat["Enabled"] as? Int ?? 0) == 1
        s.natServiceID = nat["PrimaryService"] as? String
        s.natDevices = nat["SharingDevices"] as? [String] ?? []
        if let ap = nat["AirPort"] as? [String: Any] { s.natAirPort = (ap["Enabled"] as? Int ?? 0) == 1 }
    }
    let wanted = s.natDevices + (s.natAirPort ? ["ap1"] : [])
    let bridges = ifs.filter { $0.key.hasPrefix("bridge1") && $0.value.inet != nil }.keys.sorted()
    s.bridge = wanted.isEmpty
        ? bridges.first
        : bridges.first(where: { b in ifs[b]!.members.contains(where: { wanted.contains($0) }) })

    if let st = try? String(contentsOfFile: "/var/run/sharevpn.state", encoding: .utf8) {
        for line in st.split(separator: "\n") where line.hasPrefix("vpn=") {
            let v = String(line.dropFirst(4))
            if ifs[v] != nil, s.bridge != nil { s.ruleVPN = v }
        }
    }

    if let prefs = SCPreferencesCreate(nil, "ShareVPN" as CFString, nil),
       let all = (SCNetworkSetCopyCurrent(prefs).flatMap { SCNetworkSetCopyServices($0) as? [SCNetworkService] })
                 ?? (SCNetworkServiceCopyAll(prefs) as? [SCNetworkService]) {
        for svc in all {
            guard let id = SCNetworkServiceGetServiceID(svc) as String?,
                  let name = SCNetworkServiceGetName(svc) as String?,
                  let iface = SCNetworkServiceGetInterface(svc),
                  let bsd = SCNetworkInterfaceGetBSDName(iface) as String? else { continue }
            let type = SCNetworkInterfaceGetInterfaceType(iface) as String?
            let wifi = type == (kSCNetworkInterfaceTypeIEEE80211 as String)
            guard !s.services.contains(where: { $0.dev == bsd }) else { continue }
            s.services.append(NetService(id: id, name: name, dev: bsd, isWiFi: wifi))
        }
    }
    return s
}

// MARK: - Model

@MainActor
final class Model: ObservableObject {
    @Published var snap = Snapshot()
    @Published var vpnChoice: String = UserDefaults.standard.string(forKey: "vpnChoice") ?? "auto"
    @Published var busy = false
    @Published var message = ""

    var sourceService: NetService? { snap.services.first { $0.id == snap.natServiceID } }
    var sourceIsWiFi: Bool { sourceService?.isWiFi ?? false }

    func name(forDevice dev: String) -> String {
        snap.services.first(where: { $0.dev == dev }).map { "\($0.name) (\(dev))" } ?? dev
    }

    func refresh() {
        Task.detached {
            let s = takeSnapshot()
            await MainActor.run {
                self.snap = s
                if self.vpnChoice != "auto", self.vpnChoice != "direct", !s.vpnCandidates.contains(self.vpnChoice) {
                    self.vpnChoice = "auto"
                }
            }
        }
    }

    func privileged(_ sub: String, env: [String: String], lang: Lang) {
        guard let script = Bundle.main.path(forResource: "share-vpn", ofType: "sh") else {
            message = tr("msg_no_script", lang); return
        }
        busy = true
        message = tr("working", lang)
        let sq: (String) -> String = { "'" + $0.replacingOccurrences(of: "'", with: "'\\''") + "'" }
        let envs = env.map { "\($0.key)=\(sq($0.value))" }.sorted().joined(separator: " ")
        let cmd = "\(envs) /bin/bash \(sq(script)) \(sub) 2>&1"
        let esc = cmd.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        let osa = "do shell script \"\(esc)\" with administrator privileges"
        Task.detached {
            let (code, out) = runProcess("/usr/bin/osascript", ["-e", osa])
            var text = out.trimmingCharacters(in: .whitespacesAndNewlines)
            if code != 0 {
                if text.contains("-128") || text.localizedCaseInsensitiveContains("User canceled") {
                    text = tr("cancelled", lang)
                } else {
                    text = text.replacingOccurrences(of: "execution error: ", with: "")
                    // osascript appends the exit status, e.g. " (1)"
                    if let r = text.range(of: #" \(\d+\)$"#, options: .regularExpression) { text.removeSubrange(r) }
                    text = localizedResult(text, lang)
                }
            } else {
                text = localizedResult(text, lang)
            }
            let finalText = text
            await MainActor.run {
                self.busy = false
                self.message = finalText
                self.refresh()
            }
        }
    }

    func apply(lang: Lang) {
        UserDefaults.standard.set(vpnChoice, forKey: "vpnChoice")
        privileged("on", env: ["VPN_MODE": vpnChoice], lang: lang)
    }

    func remove(lang: Lang) {
        privileged("off", env: [:], lang: lang)
    }
}

// MARK: - UI

struct Row: View {
    let label: String; let value: String; let on: Bool
    var body: some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Circle().fill(on ? Color.green : Color.gray.opacity(0.5)).frame(width: 8, height: 8)
            Text(value)
        }
    }
}

struct PlainRow: View {
    let label: String; let value: String
    var body: some View {
        HStack(alignment: .top) {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).multilineTextAlignment(.trailing)
        }
    }
}

struct ContentView: View {
    @StateObject private var m = Model()
    private static let defaultLang = (Locale.preferredLanguages.first ?? "").hasPrefix("fa") ? Lang.fa.rawValue : Lang.en.rawValue
    @AppStorage("lang") private var langRaw = ContentView.defaultLang
    private var lang: Lang { Lang(rawValue: langRaw) ?? .en }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(tr("title", lang)).font(.title2.bold())
                    Text(tr("subtitle", lang)).font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
                Picker("", selection: $langRaw) {
                    ForEach(Lang.allCases) { Text($0.label).tag($0.rawValue) }
                }
                .pickerStyle(.segmented).labelsHidden().frame(width: 160)
            }
            .padding([.horizontal, .top], 20).padding(.bottom, 8)

            TabView {
                settings.tabItem { Text(tr("tab_settings", lang)) }
                help.tabItem { Text(tr("tab_help", lang)) }
            }
            .padding(.horizontal, 12).padding(.bottom, 4)

            footer
        }
        .environment(\.layoutDirection, lang == .fa ? .rightToLeft : .leftToRight)
        .frame(minWidth: 600, minHeight: 640)
        .onAppear { m.refresh() }
        .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { _ in
            if !m.busy { m.refresh() }
        }
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Text("\(tr("title", lang)) \(version)")
            Text("·")
            Text("\(tr("developer", lang)): \(developerName)")
            Text("·")
            Link(tr("download", lang), destination: URL(string: downloadURL)!)
            Text("·")
            Link(tr("github", lang), destination: URL(string: projectURL)!)
            Spacer()
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    private var sharedToText: String {
        var parts = m.snap.natDevices.map { m.name(forDevice: $0) }
        if m.snap.natAirPort { parts.append(tr("hotspot", lang)) }
        return parts.isEmpty ? tr("none", lang) : parts.joined(separator: "\n")
    }

    private var settings: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                GroupBox(label: Text(tr("status", lang)).font(.headline)) {
                    VStack(spacing: 8) {
                        Row(label: tr("vpn", lang),
                            value: m.snap.detectedVPN ?? tr("vpn_none", lang), on: m.snap.detectedVPN != nil)
                        Row(label: tr("sharing", lang),
                            value: m.snap.bridge.map { "\(tr("sharing_on", lang)) (\($0))" } ?? tr("sharing_off", lang),
                            on: m.snap.bridge != nil)
                        Row(label: tr("routing", lang),
                            value: m.snap.ruleVPN.map { "\(tr("routing_on", lang)) (\($0))" } ?? tr("routing_off", lang),
                            on: m.snap.ruleVPN != nil)
                    }.padding(.top, 4)
                }

                GroupBox(label: Text(tr("sharing_box", lang)).font(.headline)) {
                    VStack(alignment: .leading, spacing: 8) {
                        PlainRow(label: tr("source", lang),
                                 value: m.sourceService.map { "\($0.name) (\($0.dev))" } ?? tr("unknown", lang))
                        PlainRow(label: tr("shared_to", lang), value: sharedToText)
                        if m.snap.natAirPort && m.sourceIsWiFi {
                            Text(tr("hotspot_warn", lang)).font(.caption).foregroundStyle(.orange)
                        }
                        Text(tr("sharing_note", lang)).font(.caption).foregroundStyle(.secondary)
                        Button(tr("open_settings", lang)) {
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Sharing-Settings.extension")!)
                        }
                    }.padding(.top, 4)
                }

                GroupBox(label: Text(tr("route_box", lang)).font(.headline)) {
                    VStack(alignment: .leading, spacing: 10) {
                        Picker(tr("route", lang), selection: $m.vpnChoice) {
                            Text(tr("route_auto", lang)).tag("auto")
                            ForEach(m.snap.vpnCandidates, id: \.self) { Text("VPN: \($0)").tag($0) }
                            Text(tr("route_direct", lang)).tag("direct")
                        }
                        Text(tr("route_hint", lang)).font(.caption).foregroundStyle(.secondary)
                    }.padding(.top, 4)
                }

                HStack {
                    Button(tr("apply", lang)) { m.apply(lang: lang) }
                        .buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                    Button(tr("remove", lang)) { m.remove(lang: lang) }
                    if m.busy { ProgressView().controlSize(.small) }
                    Spacer()
                    Button(tr("refresh", lang)) { m.refresh() }
                }
                .disabled(m.busy)

                if !m.message.isEmpty {
                    Text(m.message)
                        .font(.system(.callout, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(14)
        }
    }

    private var help: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(helpSections(lang)) { sec in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(sec.heading).font(.headline)
                        Text(sec.body).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
        }
    }
}

@main
struct ShareVPNApp: App {
    init() {
        // Debug aid: `ShareVPN --snapshot` prints what the app detects, then exits.
        if CommandLine.arguments.contains("--snapshot") {
            let s = takeSnapshot()
            print("services:", s.services.map { "\($0.name)[\($0.dev)\($0.isWiFi ? ",wifi" : "")] \($0.id)" })
            print("vpnCandidates:", s.vpnCandidates, "detected:", s.detectedVPN ?? "none")
            print("bridge:", s.bridge ?? "none", "ruleVPN:", s.ruleVPN ?? "none")
            print("nat: enabled=\(s.natEnabled) service=\(s.natServiceID ?? "-") devices=\(s.natDevices) airport=\(s.natAirPort)")
            exit(0)
        }
    }
    var body: some Scene {
        WindowGroup { ContentView() }
            .windowResizability(.contentMinSize)
    }
}
