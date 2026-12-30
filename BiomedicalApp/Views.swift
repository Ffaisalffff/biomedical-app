import SwiftUI
import CryptoKit

extension Color {
    init(hex: UInt) {
        self.init(red: Double((hex >> 16) & 0xff) / 255,
                  green: Double((hex >> 8) & 0xff) / 255,
                  blue: Double(hex & 0xff) / 255)
    }
    static let spaceBg = Color(hex: 0xeef4f1)
    static let spaceSurface2 = Color(hex: 0xe2ede8)
    static let spaceText = Color(hex: 0x10231f)
    static let spaceMuted = Color(hex: 0x5b7269)
    static let spaceBorder = Color(hex: 0xd3e0da)
    static let spacePrimary = Color(hex: 0x00936f)
    static let spacePrimarySoft = Color(hex: 0xd9f2e8)
    static let spaceAmber = Color(hex: 0xb97a14)
    static let spaceAmberSoft = Color(hex: 0xfbeed3)
    static let spaceDanger = Color(hex: 0xc23b34)
    static let spaceDangerSoft = Color(hex: 0xfbe3e1)
    static let monitor = Color(hex: 0x062a33)
    static let monitor2 = Color(hex: 0x0a3844)
    static let pulse = Color(hex: 0x2ee6a8)
    static let pulseText = Color(hex: 0x9fd8c4)
    static let onPulse = Color(hex: 0x04231a)
}

struct RootView: View {
    @State private var unlocked = false
    var body: some View {
        if unlocked { HomeView(lock: { unlocked = false }) }
        else { LockView(unlock: { unlocked = true }) }
    }
}

struct LockView: View {
    let unlock: () -> Void
    @State private var code = ""
    @State private var error = false
    private let correctCodeHash = "fc47b34e36f4032acd1ca2192a7b9b097011ccbfe3d8e27b04bb6999e000578d"

    var body: some View {
        ZStack {
            Color.monitor.ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer()
                Image(systemName: "lock.fill")
                    .font(.system(size: 34)).foregroundStyle(Color.pulse)
                    .frame(width: 84, height: 84)
                    .background(Color.pulse.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                Text("Faisal Engineer App").font(.title.bold()).foregroundStyle(.white)
                Text("أدخل رمز الدخول لفتح التطبيق").foregroundStyle(Color.pulseText)
                HStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .stroke(error ? Color(hex: 0xff8a80) : Color.pulse, lineWidth: 2)
                            .background(Circle().fill(i < code.count ? Color.pulse : Color.clear))
                            .frame(width: 18, height: 18)
                    }
                }.environment(\.layoutDirection, .leftToRight)
                if error { Text("الرمز غير صحيح").foregroundStyle(Color(hex: 0xff8a80)) }
                VStack(spacing: 14) {
                    ForEach([["1","2","3"],["4","5","6"],["7","8","9"],["","0","⌫"]], id: \.self) { row in
                        HStack(spacing: 18) {
                            ForEach(row, id: \.self) { key in
                                Button { tap(key) } label: {
                                    Text(key).font(.title2.monospacedDigit().bold()).foregroundStyle(.white)
                                        .frame(width: 64, height: 64)
                                        .background(key.isEmpty ? Color.clear : Color.white.opacity(0.10))
                                        .clipShape(Circle())
                                }.disabled(key.isEmpty)
                            }
                        }
                    }
                }.environment(\.layoutDirection, .leftToRight)
                Spacer()
            }.padding()
        }
    }
    private func tap(_ key: String) {
        error = false
        if key == "⌫" { if !code.isEmpty { code.removeLast() }; return }
        guard code.count < 3 else { return }
        code += key
        if code.count == 3 {
            if SHA256.hash(data: Data(code.utf8)).map({ String(format: "%02x", $0) }).joined() == correctCodeHash { unlock() }
            else { error = true; code = "" }
        }
    }
}

enum Section: String, CaseIterable, Identifiable {
    case today = "اليوم", jobs = "وظائف", roadmap = "خارطة", maintenance = "صيانة",
         sites = "مواقع", simulation = "محاكاة", devices = "أجهزة", projects = "مشاريع",
         study = "مذاكرة", myList = "قائمتي"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .today: return "newspaper.fill"
        case .jobs: return "briefcase.fill"
        case .roadmap: return "map.fill"
        case .maintenance: return "wrench.and.screwdriver.fill"
        case .sites: return "globe"
        case .simulation: return "waveform.path.ecg"
        case .devices: return "stethoscope"
        case .projects: return "lightbulb.fill"
        case .study: return "graduationcap.fill"
        case .myList: return "checklist"
        }
    }
}

struct HomeView: View {
    let lock: () -> Void
    @State private var section: Section = .today
    @StateObject private var newsLoader = FeedLoader(kind: .today)
    @StateObject private var jobsLoader = FeedLoader(kind: .jobs)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    banner
                    tabsCard
                    content
                }.padding(14)
            }
            .refreshable {
                if section == .today { await newsLoader.load() }
                if section == .jobs { await jobsLoader.load() }
            }
            .background(Color.spaceBg)
            .navigationBarHidden(true)
        }
        .tint(Color.spacePrimary)
    }

    private var banner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("الرياض").font(.caption.bold()).foregroundStyle(Color.pulseText)
                Spacer()
                Button(action: lock) {
                    Label("اقفل", systemImage: "lock.fill").font(.caption.bold())
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.white.opacity(0.12)).clipShape(Capsule())
                }.foregroundStyle(.white)
            }
            Text("كل شي يخص تخصصك، في مكان واحد")
                .font(.title2.bold()).foregroundStyle(.white)
            Text("Faisal Engineer App — الهندسة الطبية الحيوية")
                .font(.subheadline).foregroundStyle(Color(hex: 0xcfe8de))
            ECGLine(color: .pulse).frame(height: 44)
            HStack(spacing: 8) {
                chip("\(AppData.devices.count) جهاز")
                chip("\(AppData.roadmap.count) خطوة مهنية")
                chip("\(AppData.questions.count) سؤال مذاكرة")
            }
        }
        .padding(18)
        .background(LinearGradient(colors: [.monitor, .monitor2], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func chip(_ text: String) -> some View {
        Text(text).font(.caption.bold()).foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Color.white.opacity(0.12)).clipShape(Capsule())
    }

    private var tabsCard: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 6) {
            ForEach(Section.allCases) { s in
                Button { section = s } label: {
                    VStack(spacing: 4) {
                        Image(systemName: s.icon).font(.body)
                        Text(s.rawValue).font(.caption2.bold())
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(section == s ? Color.spacePrimary : Color.clear)
                    .foregroundStyle(section == s ? Color.white : Color.spaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(8).background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.spaceBorder))
    }

    @ViewBuilder private var content: some View {
        switch section {
        case .today: TodayView(loader: newsLoader)
        case .jobs: JobsView(loader: jobsLoader)
        case .roadmap: RoadmapView()
        case .maintenance: MaintenanceView()
        case .sites: SitesView()
        case .simulation: SimulationView()
        case .devices: DevicesView()
        case .projects: ProjectsView()
        case .study: StudyView()
        case .myList: MyListView()
        }
    }
}

struct ECGLine: View {
    var color: Color = .pulse
    var body: some View {
        Canvas { ctx, size in
            var path = Path()
            let pts: [(Double, Double)] = [(0,0.55),(0.18,0.55),(0.24,0.4),(0.30,0.55),(0.36,0.55),(0.40,0.75),(0.44,0.08),(0.48,0.68),(0.52,0.55),(0.62,0.55),(0.68,0.38),(0.74,0.55),(1,0.55)]
            for (i, p) in pts.enumerated() {
                let pt = CGPoint(x: p.0 * size.width, y: p.1 * size.height)
                if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            ctx.stroke(path, with: .color(color), lineWidth: 2.5)
        }
    }
}

struct SectionHeader: View {
    let title: String; let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title3.bold()).foregroundStyle(Color.spaceText)
            Text(subtitle).font(.subheadline).foregroundStyle(Color.spaceMuted)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16).background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.spaceBorder))
    }
}

struct Pill: View {
    let text: String; var amber = false; var danger = false
    var body: some View {
        Text(text).font(.caption.bold())
            .foregroundStyle(danger ? Color.spaceDanger : amber ? Color.spaceAmber : Color.spacePrimary)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(danger ? Color.spaceDangerSoft : amber ? Color.spaceAmberSoft : Color.spacePrimarySoft)
            .clipShape(Capsule())
    }
}


struct LinkCard: View {
    let title: String; let subtitle: String; let url: String; var pill: String? = nil
    @Environment(\.openURL) private var openURL
    var body: some View {
        Button {
            if let u = URL(string: url) { openURL(u) }
        } label: {
            Card {
                if let pill { HStack { Pill(text: pill, amber: true); Spacer() } }
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.headline).foregroundStyle(Color.spaceText)
                            .multilineTextAlignment(.leading)
                        Text(subtitle).font(.subheadline).foregroundStyle(Color.spaceMuted)
                            .multilineTextAlignment(.leading)
                        Label("افتح الموقع الرسمي", systemImage: "arrow.up.left.square.fill")
                            .font(.subheadline.bold()).foregroundStyle(Color.spacePrimary)
                    }
                    Spacer()
                    Image(systemName: "chevron.left").foregroundStyle(Color.spaceMuted)
                }
            }
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }
}


// MARK: - Live feeds (RSS, no keys)
struct LiveItem: Identifiable {
    var id: String { link }
    let title: String; let link: String; let source: String
    let category: String; let date: Date?
}
enum FeedKind { case today, jobs }

@MainActor final class FeedLoader: ObservableObject {
    @Published var items: [LiveItem] = []
    @Published var loading = false
    @Published var failed = false
    @Published var lastUpdated: Date? = nil
    let kind: FeedKind
    init(kind: FeedKind) { self.kind = kind }
    private var queries: [(String, String)] {
        switch kind {
        case .today: return [
            ("أخبار", "\"أجهزة طبية\" السعودية"),
            ("أخبار", "\"هندسة طبية حيوية\""),
            ("أخبار", "\"ذكاء اصطناعي\" طبي أجهزة"),
            ("مؤتمرات", "مؤتمر أجهزة طبية السعودية"),
            ("مؤتمرات", "مؤتمر هندسة طبية حيوية الرياض"),
            ("مؤتمرات", "ملتقى صحي مؤتمر الرياض أجهزة")]
        case .jobs: return [
            ("وظائف", "وظائف فني أجهزة طبية الرياض"),
            ("وظائف", "وظائف مهندس طبي حيوي السعودية"),
            ("تدريب", "تدريب أجهزة طبية تمهير"),
            ("وظائف", "biomedical engineer jobs Riyadh Saudi")]
        }
    }
    func load() async {
        if loading { return }
        loading = true; failed = false
        var all: [LiveItem] = []
        await withTaskGroup(of: [LiveItem].self) { group in
            for (cat, q) in queries {
                group.addTask { await Self.fetch(category: cat, query: q) }
            }
            for await part in group { all += part }
        }
        var seen = Set<String>(); var unique: [LiveItem] = []
        for item in all.sorted(by: { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }) {
            if seen.insert(item.link).inserted { unique.append(item) }
        }
        if unique.isEmpty { failed = true } else { items = Array(unique.prefix(40)) }
        lastUpdated = Date()
        loading = false
    }
    private static func fetch(category: String, query: String) async -> [LiveItem] {
        var c = URLComponents(string: "https://news.google.com/rss/search")!
        c.queryItems = [URLQueryItem(name: "q", value: query),
                        URLQueryItem(name: "hl", value: "ar"),
                        URLQueryItem(name: "gl", value: "SA"),
                        URLQueryItem(name: "ceid", value: "SA:ar")]
        guard let url = c.url else { return [] }
        var req = URLRequest(url: url); req.timeoutInterval = 20
        req.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")
        guard let (data, _) = try? await URLSession.shared.data(for: req) else { return [] }
        return RSSParser(category: category).parse(data)
    }
}

final class RSSParser: NSObject, XMLParserDelegate {
    let category: String
    init(category: String) { self.category = category }
    private var items: [LiveItem] = []
    private var current: [String: String] = [:]
    private var field = ""; private var text = ""; private var inItem = false
    func parse(_ data: Data) -> [LiveItem] {
        let parser = XMLParser(data: data); parser.delegate = self; parser.parse()
        return items
    }
    func parser(_ p: XMLParser, didStartElement e: String, namespaceURI: String?,
                qualifiedName q: String?, attributes a: [String: String]) {
        if e == "item" { inItem = true; current = [:] }
        field = e; text = ""
    }
    func parser(_ p: XMLParser, foundCharacters s: String) { if inItem { text += s } }
    func parser(_ p: XMLParser, didEndElement e: String, namespaceURI: String?, qualifiedName q: String?) {
        if inItem && ["title","link","pubDate","source"].contains(e) {
            current[e] = text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if e == "item" {
            inItem = false
            guard let title = current["title"], let link = current["link"],
                  !title.isEmpty, link.hasPrefix("http") else { return }
            let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX")
            f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
            items.append(LiveItem(title: title, link: link,
                                  source: current["source"] ?? "Google News",
                                  category: category, date: f.date(from: current["pubDate"] ?? "")))
        }
    }
}

struct RefreshBar: View {
    @ObservedObject var loader: FeedLoader
    var body: some View {
        HStack(spacing: 10) {
            Button { Task { await loader.load() } } label: {
                Label(loader.loading ? "يحدّث…" : "حدّث الآن", systemImage: "arrow.clockwise")
                    .font(.subheadline.bold()).foregroundStyle(.white)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Color.spacePrimary).clipShape(Capsule())
            }.disabled(loader.loading)
            if loader.loading { ProgressView() }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("آخر تحديث").font(.caption).foregroundStyle(Color.spaceMuted)
                Text(loader.lastUpdated.map(Self.format) ?? "لسا ما تحدّث")
                    .font(.caption.bold()).foregroundStyle(Color.spaceText)
            }
        }
        .padding(12).background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.spaceBorder))
    }
    static func format(_ d: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ar_SA")
        f.timeZone = TimeZone(identifier: "Asia/Riyadh")
        f.dateFormat = "d MMM، h:mm a"; return f.string(from: d)
    }
}

struct LiveItemCard: View {
    let item: LiveItem
    @Environment(\.openURL) private var openURL
    var body: some View {
        Button { if let u = URL(string: item.link) { openURL(u) } } label: {
            Card {
                HStack(spacing: 8) {
                    Pill(text: item.category, amber: item.category != "أخبار")
                    Text(item.source).font(.caption).foregroundStyle(Color.spaceMuted).lineLimit(1)
                    Spacer()
                    if let d = item.date {
                        Text(RefreshBar.format(d)).font(.caption).foregroundStyle(Color.spaceMuted)
                    }
                }
                Text(item.title).font(.headline).foregroundStyle(Color.spaceText)
                    .multilineTextAlignment(.leading)
                Label("افتح الخبر", systemImage: "arrow.up.left.square.fill")
                    .font(.subheadline.bold()).foregroundStyle(Color.spacePrimary)
            }
        }.buttonStyle(.plain)
    }
}

struct TodayView: View {
    @ObservedObject var loader: FeedLoader
    @State private var filter = "الكل"
    private var shown: [LiveItem] {
        filter == "الكل" ? loader.items : loader.items.filter { $0.category == filter }
    }
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "خلاصة اليوم", subtitle: "أخبار الأجهزة الطبية والذكاء الطبي والمؤتمرات — اسحب للتحديث")
            RefreshBar(loader: loader)
            HStack(spacing: 8) {
                ForEach(["الكل", "أخبار", "مؤتمرات"], id: \.self) { f in
                    Button(f) { filter = f }
                        .font(.subheadline.bold())
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(filter == f ? Color.spacePrimary : Color.white)
                        .foregroundStyle(filter == f ? Color.white : Color.spaceMuted)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.spaceBorder))
                }
                Spacer()
            }
            if loader.loading && loader.items.isEmpty {
                Card { HStack { ProgressView(); Text("نجيب أحدث الأخبار والمؤتمرات…") } }
            } else if loader.failed && loader.items.isEmpty {
                Card {
                    Text("ما قدرنا نجيب الأخبار، تأكد من النت واضغط حدّث الآن.")
                        .foregroundStyle(Color.spaceDanger)
                }
            } else if shown.isEmpty {
                Card { Text("ما فيه عناصر بهذا القسم حالياً، جرّب التحديث.").foregroundStyle(Color.spaceMuted) }
            }
            ForEach(shown) { LiveItemCard(item: $0) }
        }
        .task { if loader.items.isEmpty { await loader.load() } }
    }
}

struct JobsView: View {
    @ObservedObject var loader: FeedLoader
    private let jobs: [(String, String, String)] = [
        ("جدارات — بوابة التوظيف الحكومي", "وظائف القطاعين العام والخاص بالرياض", "https://jadarat.sa/"),
        ("تمهير — التدريب على رأس العمل", "فرص تدريب الخريجين عبر طاقات", "https://www.taqat.sa/"),
        ("مستشفى الملك فيصل التخصصي — التوظيف", "وظائف وتدريب بالرياض", "https://www.kfshrc.edu.sa/careers"),
    ]
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "الوظائف وفرص التدريب", subtitle: "فرص حية بالسعودية — اسحب للتحديث")
            RefreshBar(loader: loader)
            if loader.loading && loader.items.isEmpty {
                Card { HStack { ProgressView(); Text("نجيب أحدث الوظائف والتدريب…") } }
            } else if loader.failed && loader.items.isEmpty {
                Card { Text("ما قدرنا نجيب الفرص، تأكد من النت واضغط حدّث الآن.").foregroundStyle(Color.spaceDanger) }
            }
            ForEach(loader.items) { LiveItemCard(item: $0) }
            SectionHeader(title: "بوابات رسمية", subtitle: "اضغط أي بطاقة لفتح الموقع الرسمي")
            ForEach(jobs, id: \.0) { job in
                LinkCard(title: job.0, subtitle: job.1, url: job.2, pill: "فرصة")
            }
        }
        .task { if loader.items.isEmpty { await loader.load() } }
    }
}

struct RoadmapView: View {
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "خارطة طريقك المهنية بالرياض", subtitle: "شهادات وتدريب ووظائف مرتبة بالأولوية")
            ForEach(AppData.roadmap) { item in
                Card {
                    HStack {
                        Text("\(item.priority)").font(.headline.monospacedDigit()).foregroundStyle(.white)
                            .frame(width: 30, height: 30).background(Color.monitor).clipShape(Circle())
                        Text(item.title).font(.headline).foregroundStyle(Color.spaceText)
                        Spacer(); Pill(text: item.category)
                    }
                    Text(item.detail).font(.subheadline).foregroundStyle(Color.spaceMuted)
                    Label(item.action, systemImage: "arrow.left.circle.fill")
                        .font(.subheadline.bold()).foregroundStyle(Color.spacePrimary)
                }
            }
        }
    }
}

struct MaintenanceView: View {
    @State private var search = ""
    private var filtered: [DeviceInfo] {
        search.isEmpty ? AppData.devices : AppData.devices.filter { $0.name.contains(search) }
    }
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "صيانة الأجهزة", subtitle: "أعطال شائعة وخطوات فحص لكل جهاز")
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Color.spaceDanger)
                Text("السلامة أولاً: افصل الطاقة وتحقق قبل أي فحص داخلي.")
                    .font(.subheadline.bold()).foregroundStyle(Color.spaceDanger)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(Color.spaceDangerSoft).clipShape(RoundedRectangle(cornerRadius: 16))
            TextField("ابحث عن جهاز", text: $search)
                .padding(12).background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.spaceBorder))
            ForEach(filtered) { device in
                NavigationLink { DeviceDetailView(device: device) } label: {
                    Card {
                        HStack {
                            deviceIcon(device)
                            Text(device.name).font(.headline).foregroundStyle(Color.spaceText)
                            Spacer()
                            Image(systemName: "chevron.left").foregroundStyle(Color.spaceMuted)
                        }
                    }
                }
            }
        }
    }
}

func deviceIcon(_ device: DeviceInfo) -> some View {
    Image(systemName: device.icon).foregroundStyle(Color.pulse)
        .frame(width: 44, height: 44).background(Color.monitor)
        .clipShape(RoundedRectangle(cornerRadius: 12))
}

struct DevicesView: View {
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "موسوعة الأجهزة الطبية", subtitle: "مبدأ العمل والمكونات والأعطال والصيانة")
            ForEach(AppData.devices) { device in
                NavigationLink { DeviceDetailView(device: device) } label: {
                    Card {
                        HStack(alignment: .top, spacing: 12) {
                            deviceIcon(device)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(device.name).font(.headline).foregroundStyle(Color.spaceText)
                                Text(device.principle).font(.subheadline)
                                    .foregroundStyle(Color.spaceMuted).lineLimit(2)
                            }
                        }
                    }
                }
            }
        }
    }
}

struct DeviceDetailView: View {
    let device: DeviceInfo
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Card { Pill(text: "مبدأ العمل"); Text(device.principle).foregroundStyle(Color.spaceText) }
                Card {
                    Pill(text: "الأعطال الشائعة", danger: true)
                    ForEach(device.faults, id: \.self) { fault in
                        Label(fault, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.spaceDanger)
                    }
                }
                Card {
                    Pill(text: "خطوات الفحص")
                    ForEach(Array(device.checks.enumerated()), id: \.offset) { i, step in
                        HStack(alignment: .top) {
                            Text("\(i + 1)").bold().monospacedDigit().foregroundStyle(Color.spacePrimary)
                            Text(step).foregroundStyle(Color.spaceText)
                        }
                    }
                }
                Card {
                    Pill(text: "السلامة", danger: true)
                    Label(device.safety, systemImage: "shield.fill").foregroundStyle(Color.spaceDanger)
                }
            }.padding(14)
        }
        .background(Color.spaceBg)
        .navigationTitle(device.name).navigationBarTitleDisplayMode(.inline)
    }
}


struct SitesView: View {
    private let local: [(String, String, String)] = [
        ("الهيئة العامة للغذاء والدواء SFDA", "تنظيم الأجهزة الطبية وتراخيصها بالسعودية", "https://www.sfda.gov.sa/"),
        ("الهيئة السعودية للمهندسين", "العضوية والاعتماد المهني", "https://www.saudieng.sa/"),
        ("الهيئة السعودية للتخصصات الصحية", "التصنيف المهني والتسجيل", "https://scfhs.org.sa/"),
        ("جدارات", "بوابة التوظيف الحكومي", "https://jadarat.sa/"),
        ("تمهير — طاقات", "التدريب على رأس العمل", "https://www.taqat.sa/"),
        ("CBAHI — اعتماد المنشآت الصحية", "معايير سلامة الأجهزة والمرافق", "https://www.cbahi.gov.sa/"),
    ]
    private let global: [(String, String, String)] = [
        ("IEEE EMBS", "جمعية الهندسة الطبية والحيوية العالمية", "https://www.embs.org/"),
        ("BMES", "جمعية الهندسة الطبية الحيوية", "https://www.bmes.org/"),
        ("PhysioNet", "بيانات إشارات حيوية للبحث والمشاريع", "https://physionet.org/"),
        ("FDA — الأجهزة الطبية", "تنظيم وسلامة الأجهزة الطبية بأمريكا", "https://www.fda.gov/medical-devices"),
        ("ECRI", "سلامة وتقييم التقنيات الصحية", "https://www.ecri.org/"),
        ("AAMI", "معايير وإدارة التقنيات الصحية", "https://www.aami.org/"),
        ("IFMBE", "الاتحاد الدولي للهندسة الطبية والحيوية", "https://ifmbe.org/"),
    ]
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "مواقع تفيدنا", subtitle: "مواقع الهندسة الطبية محلياً وعالمياً")
            SectionHeader(title: "محلياً — السعودية", subtitle: "جهات رسمية وبوابات توظيف وتدريب")
            ForEach(local, id: \.0) { site in
                LinkCard(title: site.0, subtitle: "وش يفيدك: \(site.1)", url: site.2, pill: "محلي")
            }
            SectionHeader(title: "عالمياً", subtitle: "جمعيات ومعايير وبيانات بحثية")
            ForEach(global, id: \.0) { site in
                LinkCard(title: site.0, subtitle: "وش يفيدك: \(site.1)", url: site.2, pill: "عالمي")
            }
        }
    }
}

struct SimulationView: View {
    @State private var bpm = 72.0
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "محاكاة الإشارات الحيوية", subtitle: "ECG وPPG وEEG على لوحة مراقبة")
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("ECG").font(.caption.bold().monospaced()).foregroundStyle(Color.pulse)
                    Spacer()
                    Text("\(Int(bpm)) BPM").font(.headline.monospacedDigit()).foregroundStyle(Color.pulse)
                }
                ECGLine(color: .pulse).frame(height: 70)
                Text("PPG").font(.caption.bold().monospaced()).foregroundStyle(Color(hex: 0xf0b44a))
                ECGLine(color: Color(hex: 0xf0b44a)).frame(height: 44)
                Text("EEG").font(.caption.bold().monospaced()).foregroundStyle(Color(hex: 0x7cc7ff))
                ECGLine(color: Color(hex: 0x7cc7ff)).frame(height: 44)
            }
            .padding(16).background(Color.monitor)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            Card {
                Text("النبض: \(Int(bpm)) نبضة/دقيقة").bold().foregroundStyle(Color.spaceText)
                Slider(value: $bpm, in: 40...160, step: 1).tint(Color.spacePrimary)
            }
        }
    }
}

struct ProjectsView: View {
    private let projects = [
        ("مراقب نبض وأكسجين منخفض التكلفة", "متوسطة"),
        ("كاشف سقوط لكبار السن", "سهلة"),
        ("مضخة تسريب تعليمية آمنة", "متقدمة"),
        ("تحليل ECG بالذكاء الاصطناعي", "متقدمة"),
    ]
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "مشاريع تخرج قابلة للتنفيذ", subtitle: "أفكار بمكونات وخطة عمل")
            ForEach(projects, id: \.0) { p in
                Card {
                    HStack { Text(p.0).font(.headline).foregroundStyle(Color.spaceText); Spacer(); Pill(text: p.1, amber: true) }
                }
            }
        }
    }
}

struct StudyView: View {
    @State private var index = 0
    @State private var revealed = false
    private var question: StudyQuestion { AppData.questions[index] }
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "مذاكرة سؤال بسؤال", subtitle: "تكتيك الحل قبل الإجابة")
            Card {
                Pill(text: question.subject)
                Text(question.question).font(.title3.bold()).foregroundStyle(Color.spaceText)
                if revealed {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("تكتيك الحل", systemImage: "lightbulb.fill")
                            .bold().foregroundStyle(Color.spaceAmber)
                        Text(question.tactic).foregroundStyle(Color.spaceText)
                        Text(question.answer).font(.title2.bold()).foregroundStyle(Color.spacePrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(14)
                    .background(Color.spaceAmberSoft).clipShape(RoundedRectangle(cornerRadius: 14))
                }
                HStack(spacing: 10) {
                    Button(revealed ? "إخفاء الحل" : "أظهر التكتيك والحل") { revealed.toggle() }
                        .buttonStyle(.borderedProminent).tint(Color.spacePrimary)
                    Button("السؤال التالي") {
                        index = (index + 1) % AppData.questions.count; revealed = false
                    }.buttonStyle(.bordered).tint(Color.spacePrimary)
                }
                Text("سؤال \(index + 1) من \(AppData.questions.count)")
                    .font(.caption).foregroundStyle(Color.spaceMuted)
            }
        }
    }
}

struct MyListView: View {
    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "قائمتي", subtitle: "مهامك ومحفوظاتك ومشاريعك المختارة")
            HStack(spacing: 10) {
                summaryCard("\(AppData.roadmap.count)", "خطوة مهنية")
                summaryCard("\(AppData.devices.count)", "جهاز")
                summaryCard("\(AppData.questions.count)", "سؤال")
            }
            Card { Text("اختر قسماً من الأعلى وتابع تقدمك خطوة خطوة.").foregroundStyle(Color.spaceText) }
        }
    }
    private func summaryCard(_ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title.bold().monospacedDigit()).foregroundStyle(Color.spacePrimary)
            Text(label).font(.caption).foregroundStyle(Color.spaceMuted)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 16).background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.spaceBorder))
    }
}
