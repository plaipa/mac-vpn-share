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
    "subtitle": ("Share your Mac's VPN with LAN devices and PlayStation",
                 "اشتراک VPN مک با دستگاه‌های لن و پلی‌استیشن"),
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

    "source": ("Internet source", "منبع اینترنت"),
    "upstream": ("Physical connection", "اتصال فیزیکی"),
    "route": ("Send shared traffic through", "ترافیک اشتراکی از کجا برود"),
    "route_auto": ("VPN (auto-detect)", "VPN (تشخیص خودکار)"),
    "route_direct": ("Direct, without VPN", "مستقیم، بدون VPN"),
    "route_hint": ("The VPN must be connected before you press Apply.",
                   "قبل از زدن «اعمال» باید VPN وصل باشد."),

    "outputs": ("Share with", "اشتراک با"),
    "hotspot": ("Mac Wi-Fi hotspot", "هات‌اسپات وای‌فای مک"),
    "hotspot_warn": ("The Wi-Fi hotspot can't run while Wi-Fi is the internet source. Choose iPhone USB or an Ethernet connection as the physical connection.",
                     "وقتی منبع اینترنت وای‌فای است، هات‌اسپات مک روشن نمی‌شود. اتصال فیزیکی را روی iPhone USB یا اترنت بگذارید."),
    "hotspot_note": ("Hotspot name and password are set once in System Settings.",
                     "نام و رمز هات‌اسپات یک بار در System Settings تنظیم می‌شود."),
    "no_outputs": ("No other network adapters found.", "آداپتور شبکه دیگری پیدا نشد."),

    "apply": ("Apply", "اعمال"),
    "stop": ("Turn off sharing", "خاموش کردن اشتراک"),
    "restore": ("Restore original settings", "بازگردانی تنظیمات اولیه"),
    "refresh": ("Refresh", "تازه‌سازی"),
    "open_settings": ("Open Sharing settings", "باز کردن تنظیمات اشتراک"),
    "working": ("Working… enter your Mac password when asked.",
                "در حال انجام… وقتی خواسته شد رمز مک را وارد کنید."),
    "cancelled": ("Cancelled.", "لغو شد."),
    "pick_output": ("Select at least one output.", "حداقل یک خروجی انتخاب کنید."),
    "confirm_apply_title": ("Change Internet Sharing?", "اشتراک اینترنت تغییر کند؟"),
    "confirm_apply": ("This rewrites macOS Internet Sharing and restarts it. Sharing is interrupted for a few seconds. A backup of your current settings is kept.",
                      "این کار تنظیمات اشتراک اینترنت macOS را عوض و آن را ری‌استارت می‌کند. چند ثانیه اشتراک قطع می‌شود. از تنظیمات فعلی شما پشتیبان گرفته می‌شود."),
    "cancel": ("Cancel", "انصراف"),
]

func tr(_ key: String, _ lang: Lang) -> String {
    guard let v = strings[key] else { return key }
    return lang == .en ? v.en : v.fa
}

// MARK: - Help text

struct HelpSection: Identifiable { let id = UUID(); let heading: String; let body: String }

func helpSections(_ lang: Lang) -> [HelpSection] {
    if lang == .fa {
        return [
            HelpSection(heading: "چه کار می‌کند؟",
                        body: "وقتی در مک Internet Sharing روشن است، دستگاه‌های وصل‌شده (پلی‌استیشن، کامپیوتر روی کابل شبکه، گوشی روی هات‌اسپات مک) اینترنت را مستقیم از اتصال فیزیکی مک می‌گیرند و از VPN رد نمی‌شوند. این اپ ترافیک آن‌ها را به رابط VPN مک هدایت می‌کند و روی آن NAT می‌زند. همین‌طور خودِ Internet Sharing را هم می‌تواند تنظیم کند: منبع اینترنت و خروجی‌ها."),
            HelpSection(heading: "طرز استفاده",
                        body: "۱. VPN را روی مک وصل کنید.\n۲. «اتصال فیزیکی» را انتخاب کنید (مثلاً Wi-Fi یا iPhone USB).\n۳. «ترافیک اشتراکی از کجا برود» را روی VPN یا مستقیم بگذارید.\n۴. خروجی‌ها را تیک بزنید: آداپتور شبکه (لن، پلی‌استیشن) و/یا هات‌اسپات وای‌فای مک.\n۵. «اعمال» را بزنید و رمز مک را وارد کنید.\n۶. پلی‌استیشن را با کابل وصل کنید و شبکه‌اش را روی «خودکار» (DHCP) بگذارید."),
            HelpSection(heading: "هات‌اسپات وای‌فای مک",
                        body: "وای‌فای مک همزمان نمی‌تواند هم اینترنت بگیرد و هم هات‌اسپات باشد. برای روشن کردن هات‌اسپات، اتصال فیزیکی را روی iPhone USB (کابل) یا اترنت بگذارید. نام و رمز هات‌اسپات را یک بار در System Settings › General › Sharing › Internet Sharing تنظیم کنید؛ اپ همان را نگه می‌دارد."),
            HelpSection(heading: "با کدام پروتکل‌ها کار می‌کند؟",
                        body: "رابط VPN خودکار پیدا می‌شود (رابطی که مسیر پیش‌فرض اینترنت از آن می‌گذرد). IKEv2 (ipsec) تست شده. L2TP (ppp)، WireGuard و OpenVPN (utun) باید کار کنند ولی تست نشده‌اند. اپ‌های V2Box و Star VPN فقط در حالت VPN/TUN، نه حالت پروکسی. اگر VPN فقط بخشی از آدرس‌ها را بپوشاند (split tunnel) تشخیص خودکار کار نمی‌کند؛ رابط را دستی از لیست انتخاب کنید."),
            HelpSection(heading: "نکته‌ها",
                        body: "• مسیر VPN موقت است و با ری‌استارت مک یا قطع و وصل شدن VPN پاک می‌شود؛ دوباره «اعمال» را بزنید.\n• وقتی VPN قطع شود، دستگاه‌های اشتراکی اینترنت ندارند (IP واقعی لو نمی‌رود).\n• NAT پلی‌استیشن به خاطر چند لایه NAT احتمالاً «سخت» (Type 3) می‌شود.\n• اگر کند بود، MTU پلی‌استیشن را دستی روی ۱۲۸۰ بگذارید.\n• «بازگردانی تنظیمات اولیه» تنظیمات Internet Sharing را به قبل از اولین استفاده از این اپ برمی‌گرداند."),
        ]
    }
    return [
        HelpSection(heading: "What it does",
                    body: "With macOS Internet Sharing, connected devices (PlayStation, a computer on the cable, phones on the Mac's hotspot) get internet straight from the Mac's physical connection and skip the VPN. This app routes their traffic into the Mac's VPN interface and NATs it there. It can also configure Internet Sharing itself: the source and the outputs."),
        HelpSection(heading: "How to use",
                    body: "1. Connect the VPN on the Mac.\n2. Pick the Physical connection (e.g. Wi-Fi or iPhone USB).\n3. Set \"Send shared traffic through\" to VPN or Direct.\n4. Tick the outputs: network adapters (LAN, PlayStation) and/or the Mac's Wi-Fi hotspot.\n5. Press Apply and enter your Mac password.\n6. Plug the PlayStation in by cable and set its network to automatic (DHCP)."),
        HelpSection(heading: "Mac Wi-Fi hotspot",
                    body: "The Mac's Wi-Fi can't be the internet source and a hotspot at the same time. To turn the hotspot on, set the physical connection to iPhone USB (cable) or Ethernet. Set the hotspot name and password once in System Settings › General › Sharing › Internet Sharing; the app keeps them."),
        HelpSection(heading: "Which protocols work?",
                    body: "The VPN interface is detected automatically (the one carrying the default route). IKEv2 (ipsec) is tested. L2TP (ppp), WireGuard and OpenVPN (utun) should work but are untested. V2Box and Star VPN only in VPN/TUN mode, not proxy mode. If the VPN covers only some addresses (split tunnel) auto-detect won't find it; pick the interface from the list instead."),
        HelpSection(heading: "Notes",
                    body: "• The VPN routing is temporary: it disappears on reboot or when the VPN reconnects. Press Apply again.\n• If the VPN drops, shared devices lose internet (your real IP is never exposed).\n• The PlayStation's NAT type will likely be \"Strict\" (Type 3) because of several NAT layers.\n• If it is slow, set the PlayStation's MTU manually to 1280.\n• \"Restore original settings\" puts Internet Sharing back to how it was before you first used this app."),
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

func parseIfconfig() -> [String: String?] {   // name -> IPv4 (nil if none)
    let (_, out) = runProcess("/sbin/ifconfig", [])
    var result: [String: String?] = [:]
    var current: String?
    for line in out.split(separator: "\n", omittingEmptySubsequences: false) {
        if let first = line.first, first != "\t", first != " ", let colon = line.firstIndex(of: ":") {
            current = String(line[line.startIndex..<colon])
            result[current!] = .some(nil)
        } else if let name = current {
            let t = line.trimmingCharacters(in: .whitespaces)
            if t.hasPrefix("inet "), result[name] == .some(nil) {
                result[name] = String(t.split(separator: " ")[1])
            }
        }
    }
    return result
}

func takeSnapshot() -> Snapshot {
    var s = Snapshot()
    let ifs = parseIfconfig()

    s.vpnCandidates = ifs.compactMap { (k, v) -> String? in
        guard v != nil else { return nil }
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
    s.bridge = ifs.compactMap { (k, v) -> String? in (k.hasPrefix("bridge1") && v != nil) ? k : nil }.sorted().first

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
            guard SCNetworkServiceGetEnabled(svc),
                  let id = SCNetworkServiceGetServiceID(svc) as String?,
                  let name = SCNetworkServiceGetName(svc) as String?,
                  let iface = SCNetworkServiceGetInterface(svc),
                  let bsd = SCNetworkInterfaceGetBSDName(iface) as String? else { continue }
            let type = SCNetworkInterfaceGetInterfaceType(iface) as String?
            let wifi = type == (kSCNetworkInterfaceTypeIEEE80211 as String)
            // Skip stale services (adapter not present now) and duplicates of the same device.
            guard ifs[bsd] != nil, !s.services.contains(where: { $0.dev == bsd }) else { continue }
            s.services.append(NetService(id: id, name: name, dev: bsd, isWiFi: wifi))
        }
    }

    if let root = NSDictionary(contentsOfFile: "/Library/Preferences/SystemConfiguration/com.apple.nat.plist") as? [String: Any],
       let nat = root["NAT"] as? [String: Any] {
        s.natEnabled = (nat["Enabled"] as? Int ?? 0) == 1
        s.natServiceID = nat["PrimaryService"] as? String
        s.natDevices = nat["SharingDevices"] as? [String] ?? []
        if let ap = nat["AirPort"] as? [String: Any] { s.natAirPort = (ap["Enabled"] as? Int ?? 0) == 1 }
    }
    return s
}

// MARK: - Model

final class Model: ObservableObject {
    @Published var snap = Snapshot()
    @Published var upstreamID: String = UserDefaults.standard.string(forKey: "upstreamID") ?? ""
    @Published var vpnChoice: String = UserDefaults.standard.string(forKey: "vpnChoice") ?? "auto"
    @Published var outputs: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "outputs") ?? [])
    @Published var hotspot: Bool = UserDefaults.standard.bool(forKey: "hotspot")
    @Published var busy = false
    @Published var message = ""
    private var initialised = false

    var upstream: NetService? { snap.services.first { $0.id == upstreamID } }
    var upstreamIsWiFi: Bool { upstream?.isWiFi ?? false }
    var outputChoices: [NetService] { snap.services.filter { !$0.isWiFi && $0.id != upstreamID } }

    func refresh() {
        DispatchQueue.global().async {
            let s = takeSnapshot()
            DispatchQueue.main.async {
                self.snap = s
                if !self.initialised { self.initialise(from: s) }
            }
        }
    }

    private func initialise(from s: Snapshot) {
        initialised = true
        let hasSaved = UserDefaults.standard.object(forKey: "upstreamID") != nil
        if !hasSaved {
            upstreamID = s.natServiceID ?? s.services.first(where: { $0.isWiFi })?.id ?? s.services.first?.id ?? ""
            outputs = Set(s.natDevices)
            hotspot = s.natAirPort
        }
        if upstream == nil { upstreamID = s.services.first?.id ?? "" }
        if upstreamIsWiFi { hotspot = false }
        if vpnChoice != "auto", vpnChoice != "direct", !s.vpnCandidates.contains(vpnChoice) { vpnChoice = "auto" }
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(upstreamID, forKey: "upstreamID")
        d.set(vpnChoice, forKey: "vpnChoice")
        d.set(Array(outputs), forKey: "outputs")
        d.set(hotspot, forKey: "hotspot")
    }

    func privileged(_ sub: String, env: [String: String], lang: Lang) {
        guard let script = Bundle.main.path(forResource: "share-vpn", ofType: "sh") else {
            message = "share-vpn.sh not found in the app bundle."; return
        }
        busy = true
        message = tr("working", lang)
        let sq: (String) -> String = { "'" + $0.replacingOccurrences(of: "'", with: "'\\''") + "'" }
        let envs = env.map { "\($0.key)=\(sq($0.value))" }.sorted().joined(separator: " ")
        let cmd = "\(envs) /bin/bash \(sq(script)) \(sub) 2>&1"
        let esc = cmd.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        let osa = "do shell script \"\(esc)\" with administrator privileges"
        DispatchQueue.global().async {
            let (code, out) = runProcess("/usr/bin/osascript", ["-e", osa])
            var text = out.trimmingCharacters(in: .whitespacesAndNewlines)
            if code != 0 {
                if text.contains("-128") || text.localizedCaseInsensitiveContains("User canceled") {
                    text = tr("cancelled", lang)
                } else {
                    text = text.replacingOccurrences(of: "execution error: ", with: "")
                }
            }
            DispatchQueue.main.async {
                self.busy = false
                self.message = text
                self.refresh()
            }
        }
    }

    func apply(lang: Lang) {
        guard let up = upstream else { return }
        let devs = outputs.filter { d in outputChoices.contains(where: { $0.dev == d }) }
        if devs.isEmpty && !(hotspot && !up.isWiFi) { message = tr("pick_output", lang); return }
        save()
        privileged("apply", env: [
            "SOURCE_UUID": up.id, "SOURCE_DEV": up.dev, "SOURCE_NAME": up.name,
            "SOURCE_IS_WIFI": up.isWiFi ? "1" : "0",
            "DEVICES": devs.sorted().joined(separator: ","),
            "WIFI": (hotspot && !up.isWiFi) ? "1" : "0",
            "VPN_MODE": vpnChoice,
        ], lang: lang)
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

struct ContentView: View {
    @StateObject private var m = Model()
    @AppStorage("lang") private var langRaw = Lang.en.rawValue
    @State private var confirming = false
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
            .padding(.horizontal, 12).padding(.bottom, 12)
        }
        .environment(\.layoutDirection, lang == .fa ? .rightToLeft : .leftToRight)
        .frame(minWidth: 600, minHeight: 720)
        .onAppear { m.refresh() }
        .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { _ in
            if !m.busy { m.refresh() }
        }
        .alert(tr("confirm_apply_title", lang), isPresented: $confirming) {
            Button(tr("apply", lang)) { m.apply(lang: lang) }
            Button(tr("cancel", lang), role: .cancel) {}
        } message: { Text(tr("confirm_apply", lang)) }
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

                GroupBox(label: Text(tr("source", lang)).font(.headline)) {
                    VStack(alignment: .leading, spacing: 10) {
                        Picker(tr("upstream", lang), selection: $m.upstreamID) {
                            ForEach(m.snap.services) { Text("\($0.name) (\($0.dev))").tag($0.id) }
                        }
                        .onChange(of: m.upstreamID) { if m.upstreamIsWiFi { m.hotspot = false } }
                        Picker(tr("route", lang), selection: $m.vpnChoice) {
                            Text(tr("route_auto", lang)).tag("auto")
                            ForEach(m.snap.vpnCandidates, id: \.self) { Text("VPN: \($0)").tag($0) }
                            Text(tr("route_direct", lang)).tag("direct")
                        }
                        Text(tr("route_hint", lang)).font(.caption).foregroundStyle(.secondary)
                    }.padding(.top, 4)
                }

                GroupBox(label: Text(tr("outputs", lang)).font(.headline)) {
                    VStack(alignment: .leading, spacing: 8) {
                        if m.outputChoices.isEmpty { Text(tr("no_outputs", lang)).foregroundStyle(.secondary) }
                        ForEach(m.outputChoices) { svc in
                            Toggle("\(svc.name) (\(svc.dev))", isOn: Binding(
                                get: { m.outputs.contains(svc.dev) },
                                set: { on in if on { m.outputs.insert(svc.dev) } else { m.outputs.remove(svc.dev) } }))
                        }
                        Divider()
                        Toggle(tr("hotspot", lang), isOn: $m.hotspot).disabled(m.upstreamIsWiFi)
                        if m.upstreamIsWiFi {
                            Text(tr("hotspot_warn", lang)).font(.caption).foregroundStyle(.orange)
                        } else {
                            Text(tr("hotspot_note", lang)).font(.caption).foregroundStyle(.secondary)
                        }
                    }.padding(.top, 4)
                }

                HStack {
                    Button(tr("apply", lang)) { confirming = true }
                        .buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                    Button(tr("stop", lang)) { m.privileged("stop", env: [:], lang: lang) }
                    Button(tr("restore", lang)) { m.privileged("restore", env: [:], lang: lang) }
                    if m.busy { ProgressView().controlSize(.small) }
                    Spacer()
                    Button(tr("open_settings", lang)) {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Sharing-Settings.extension")!)
                    }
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
