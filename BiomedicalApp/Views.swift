import SwiftUI
import CryptoKit

struct RootView: View {
    @State private var unlocked = false

    var body: some View {
        if unlocked {
            MainTabView(lock: { unlocked = false })
        } else {
            LockView(unlock: { unlocked = true })
        }
    }
}

struct LockView: View {
    let unlock: () -> Void
    @State private var code = ""
    @State private var error = false
    private let correctCodeHash = "fc47b34e36f4032acd1ca2192a7b9b097011ccbfe3d8e27b04bb6999e000578d"

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "cross.case.fill")
                .font(.system(size: 64))
                .foregroundStyle(.teal)
            Text("تطبيق المهندس فيصل")
                .font(.largeTitle.bold())
            Text("كل شي يخص تخصصك، في مكان واحد")
                .font(.headline)
                .foregroundStyle(.teal)
                .multilineTextAlignment(.center)
            Text("أدخل رمز الدخول")
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(index < code.count ? Color.teal : Color.gray.opacity(0.3))
                        .frame(width: 18, height: 18)
                }
            }
            .environment(\.layoutDirection, .leftToRight)

            if error {
                Text("الرمز غير صحيح")
                    .foregroundStyle(.red)
            }

            VStack(spacing: 14) {
                ForEach([["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["", "0", "⌫"]], id: \.self) { row in
                    HStack(spacing: 14) {
                        ForEach(row, id: \.self) { key in
                            Button {
                                tap(key)
                            } label: {
                                Text(key)
                                    .font(.title2.bold())
                                    .frame(width: 72, height: 72)
                                    .background(key.isEmpty ? Color.clear : Color.teal.opacity(0.12))
                                    .clipShape(Circle())
                            }
                            .disabled(key.isEmpty)
                        }
                    }
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            Spacer()
        }
        .padding()
    }

    private func tap(_ key: String) {
        error = false
        if key == "⌫" {
            if !code.isEmpty { code.removeLast() }
            return
        }
        guard code.count < 3 else { return }
        code += key
        if code.count == 3 {
            if SHA256.hash(data: Data(code.utf8)).map({ String(format: "%02x", $0) }).joined() == correctCodeHash {
                unlock()
            } else {
                error = true
                code = ""
            }
        }
    }
}

struct MainTabView: View {
    let lock: () -> Void

    var body: some View {
        VStack(spacing: 2) {
            Text("تطبيق المهندس فيصل")
                .font(.title2.bold())
            Text("كل شي يخص تخصصك، في مكان واحد")
                .font(.subheadline)
                .foregroundStyle(.teal)
            TabView {
            RoadmapView(lock: lock)
                .tabItem { Label("خارطة الطريق", systemImage: "map.fill") }
            MaintenanceView(lock: lock)
                .tabItem { Label("الصيانة", systemImage: "wrench.and.screwdriver.fill") }
            DevicesView(lock: lock)
                .tabItem { Label("الأجهزة", systemImage: "stethoscope") }
            StudyView(lock: lock)
                .tabItem { Label("المذاكرة", systemImage: "book.fill") }
            }
        }
        .tint(.teal)
    }
}

private func lockButton(_ lock: @escaping () -> Void) -> some View {
    Button(action: lock) {
        Image(systemName: "lock.fill")
    }
    .accessibilityLabel("قفل التطبيق")
}

struct RoadmapView: View {
    let lock: () -> Void

    var body: some View {
        NavigationStack {
            List(AppData.roadmap) { item in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(item.priority)")
                            .font(.headline)
                            .frame(width: 30, height: 30)
                            .background(Color.teal.opacity(0.15))
                            .clipShape(Circle())
                        Text(item.title).font(.headline)
                        Spacer()
                        Text(item.category)
                            .font(.caption)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color.teal.opacity(0.12))
                            .clipShape(Capsule())
                    }
                    Text(item.detail).font(.subheadline).foregroundStyle(.secondary)
                    Label(item.action, systemImage: "arrow.left.circle.fill")
                        .font(.subheadline).foregroundStyle(.teal)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("خارطة الطريق المهنية")
            .toolbar { ToolbarItem(placement: .topBarLeading) { lockButton(lock) } }
        }
    }
}

struct MaintenanceView: View {
    let lock: () -> Void
    @State private var search = ""

    private var filtered: [DeviceInfo] {
        search.isEmpty ? AppData.devices : AppData.devices.filter { $0.name.contains(search) }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { device in
                NavigationLink {
                    DeviceDetailView(device: device, maintenance: true)
                } label: {
                    Label(device.name, systemImage: device.icon)
                }
            }
            .searchable(text: $search, prompt: "ابحث عن جهاز")
            .navigationTitle("صيانة الأجهزة")
            .toolbar { ToolbarItem(placement: .topBarLeading) { lockButton(lock) } }
        }
    }
}

struct DevicesView: View {
    let lock: () -> Void

    var body: some View {
        NavigationStack {
            List(AppData.devices) { device in
                NavigationLink {
                    DeviceDetailView(device: device, maintenance: false)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Label(device.name, systemImage: device.icon).font(.headline)
                        Text(device.principle).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                    }
                }
            }
            .navigationTitle("الأجهزة الطبية")
            .toolbar { ToolbarItem(placement: .topBarLeading) { lockButton(lock) } }
        }
    }
}

struct DeviceDetailView: View {
    let device: DeviceInfo
    let maintenance: Bool

    var body: some View {
        List {
            Section("مبدأ العمل") {
                Text(device.principle)
            }
            Section("الأعطال الشائعة") {
                ForEach(device.faults, id: \.self) { fault in
                    Label(fault, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                }
            }
            Section("خطوات الفحص") {
                ForEach(Array(device.checks.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top) {
                        Text("\(index + 1)").bold().foregroundStyle(.teal)
                        Text(step)
                    }
                }
            }
            Section("السلامة") {
                Label(device.safety, systemImage: "shield.fill")
                    .foregroundStyle(.red)
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StudyView: View {
    let lock: () -> Void
    @State private var index = 0
    @State private var revealed = false

    private var question: StudyQuestion { AppData.questions[index] }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(question.subject)
                    .font(.caption.bold())
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color.teal.opacity(0.12))
                    .clipShape(Capsule())
                Text(question.question)
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)

                if revealed {
                    VStack(spacing: 10) {
                        Label("تكتيك الحل", systemImage: "lightbulb.fill").foregroundStyle(.orange)
                        Text(question.tactic).multilineTextAlignment(.center)
                        Text(question.answer)
                            .font(.title2.bold()).foregroundStyle(.teal)
                    }
                    .padding()
                    .background(Color.teal.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                HStack(spacing: 12) {
                    Button(revealed ? "إخفاء الحل" : "أظهر التكتيك والحل") {
                        revealed.toggle()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)

                    Button("السؤال التالي") {
                        index = (index + 1) % AppData.questions.count
                        revealed = false
                    }
                    .buttonStyle(.bordered)
                }
                Text("سؤال \(index + 1) من \(AppData.questions.count)")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("المذاكرة")
            .toolbar { ToolbarItem(placement: .topBarLeading) { lockButton(lock) } }
        }
    }
}
