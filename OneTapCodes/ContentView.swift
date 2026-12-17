import SwiftUI
import UIKit
import Combine
import UniformTypeIdentifiers

private enum Ink {
    // UIKit resolves these pairs when the system appearance changes, including in sheets.
    static func pair(_ day: UInt32, _ night: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? night : day
            return UIColor(red: CGFloat(v >> 16) / 255,
                           green: CGFloat((v >> 8) & 255) / 255,
                           blue: CGFloat(v & 255) / 255, alpha: 1)
        })
    }
    static let canvas = pair(0xe6f3f2, 0x091923)
    static let panel = pair(0xf9fffe, 0x132832)
    static let pine = pair(0x062e31, 0xeffffc)
    static let teal = pair(0x005c53, 0x94f4d7)
    static let mint = Color(red: 0.69, green: 1, blue: 0.87)
    static let onMint = Color(red: 0.01, green: 0.19, blue: 0.17)
    static let pale = pair(0xd3f2e8, 0x173f40)
    static let secondary = pair(0x365756, 0xc0d8d9)

    static var donePlacement: ToolbarItemPlacement {
        #if compiler(>=6.4)
        if #available(iOS 27.0, *) { return .topBarPinnedTrailing }
        #endif
        return .confirmationAction
    }
}

private struct SeaBackground: View {
    @Environment(\.accessibilityReduceTransparency) private var reduce
    @Environment(\.colorSchemeContrast) private var contrast
    var body: some View {
        ZStack {
            Ink.canvas
            if !reduce && contrast != .increased {
                Image("Tide").resizable().scaledToFill()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped().ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
    }
}

// Reading surfaces stay visually separate from the system's floating controls.
private struct ReadingSurface: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduce
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.colorScheme) private var scheme
    var radius: CGFloat = 30
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let solid = reduce || contrast == .increased
        return content.background {
            if solid { shape.fill(Ink.panel) }
            else {
                shape.fill(.regularMaterial)
                    .overlay(shape.fill(Ink.panel.opacity(scheme == .dark ? 0.18 : 0.25)))
            }
        }
        .overlay(shape.strokeBorder(solid ? Ink.secondary : Color.white.opacity(scheme == .dark ? 0.15 : 0.72),
                                    lineWidth: solid ? 1.2 : 0.8).allowsHitTesting(false))
        .shadow(color: Color.black.opacity(solid ? 0 : 0.045), radius: 12, y: 6)
    }
}

private struct LegacyTool: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduce
    @Environment(\.colorSchemeContrast) private var contrast
    func body(content: Content) -> some View {
        let solid = reduce || contrast == .increased
        return content
            .background {
                if solid { Capsule().fill(Ink.panel) }
                else { Capsule().fill(.thinMaterial) }
            }
            .overlay(Capsule().strokeBorder(Ink.secondary.opacity(solid ? 0.78 : 0.15))
                .allowsHitTesting(false))
    }
}

private struct ToolSurface: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduce
    @Environment(\.colorSchemeContrast) private var contrast
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *), !reduce, contrast != .increased {
            content.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            content.modifier(LegacyTool())
        }
        #else
        content.modifier(LegacyTool())
        #endif
    }
}

private struct ToolCluster<Controls: View>: View {
    private let controls: () -> Controls
    init(@ViewBuilder content: @escaping () -> Controls) { controls = content }
    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 5) { controls() }
        } else {
            controls()
        }
        #else
        controls()
        #endif
    }
}

private struct CopyStyle: ViewModifier {
    var primary: Bool
    @Environment(\.accessibilityReduceTransparency) private var reduce
    @Environment(\.colorSchemeContrast) private var contrast
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *), !reduce, contrast != .increased {
            if primary {
                content.buttonStyle(.glassProminent).buttonBorderShape(.capsule).tint(Ink.mint)
            } else {
                content.buttonStyle(.glass).buttonBorderShape(.capsule)
            }
        } else { fallback(content) }
        #else
        fallback(content)
        #endif
    }
    private func fallback(_ content: Content) -> some View {
        content.buttonStyle(SolidCopyStyle(primary: primary, outlined: contrast == .increased))
    }
}

private struct SolidCopyStyle: ButtonStyle {
    let primary: Bool
    let outlined: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 12)
            .frame(minHeight: primary ? 56 : 46)
            .background(primary ? Ink.mint : Ink.pale, in: Capsule())
            .overlay(Capsule().strokeBorder(outlined ? Ink.secondary : Color.clear)
                .allowsHitTesting(false))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.78 : 1.0)
    }
}

private struct CardBackground: View {
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduce
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 34, style: .continuous)
        return ZStack {
            Color(red: 0.01, green: 0.23, blue: 0.23)
            if !reduce && contrast != .increased {
                Image("Reef").resizable()
            }
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.28), lineWidth: 0.85))
        .shadow(color: Color(red: 0, green: 0.2, blue: 0.2).opacity(0.15), radius: 13, y: 9)
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}



private struct Badge: View {
    let service: Service

    var body: some View {
        Group {
            switch service {
            case .ninghai:
                VStack(spacing: -2) {
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 20)).foregroundColor(Ink.onMint)
                    Image(systemName: "water.waves")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(.blue)
                }
            case .local:
                Text("58").font(.system(size: 23, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.96, green: 0.35, blue: 0.06))
            case .rail:
                Image(systemName: "tram.fill").font(.system(size: 24)).foregroundColor(.blue)
            case .mail:
                Image(systemName: "envelope.fill").font(.system(size: 23)).foregroundColor(.red)
            case .unknown:
                Image(systemName: "questionmark.circle.fill").font(.system(size: 26))
                    .foregroundColor(.brown)
            case .practice:
                Image(systemName: "waveform").font(.system(size: 24, weight: .bold))
                    .foregroundColor(Ink.onMint)
            }
        }
        .frame(width: 46, height: 46)
        .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Ink.pine.opacity(0.08)))
        .accessibilityHidden(true)
    }
}

private struct Dial: View {
    let example: Example
    let now: Date
    let onPine: Bool

    var body: some View {
        let amount = example.remaining(at: now)
        let tint = onPine ? Color.white : Ink.secondary
        HStack(spacing: 5) {
            ZStack {
                Circle().stroke(tint.opacity(0.24), lineWidth: 2.1)
                Circle().trim(from: 0, to: CGFloat(amount) / 300)
                    .stroke(onPine ? Ink.mint : Ink.teal, style: StrokeStyle(lineWidth: 2.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }.frame(width: onPine ? 17 : 13, height: onPine ? 17 : 13)
            Text(String(format: "%d:%02d", amount / 60, amount % 60)).monospacedDigit()
        }
        .font(.subheadline.weight(.medium))
        .foregroundColor(tint)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("有效时间")
        .accessibilityValue("剩余 \(amount / 60) 分 \(amount % 60) 秒")
    }
}

private struct LargeDigits: View {
    let example: Example
    let hidden: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var fontSize: CGFloat = 68

    var body: some View {
        let text = example.display(hidden: hidden)
        let split = typeSize.isAccessibilitySize && example.digits.count > 4
        Text(split ? text.replacingOccurrences(of: " ", with: "\n") : text)
            .font(.system(size: fontSize, weight: .bold, design: .rounded).monospacedDigit())
            .lineLimit(split ? 2 : 1).minimumScaleFactor(0.28)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(example.voiceLabel(hidden: hidden, at: Date()))
    }
}

private struct CopyNotice {
    let id = UUID()
    let exampleID: UUID
}

struct ContentView: View {
    @StateObject private var reader = DemoVoice()
    @Environment(\.scenePhase) private var phase
    @State private var automaticReading = true
    @State private var examples = Example.initial()
    @State private var alternates: Set<Service> = []
    @State private var hidden = false
    @State private var selected: Example?
    @State private var notice: CopyNotice?
    @State private var showingHelp = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            content(at: context.date)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.23), value: examples.map(\.id))
        .tint(Ink.teal)
        .sheet(item: $selected, onDismiss: { reader.stop() }) { example in
            ExampleSheet(example: example, hidden: hidden, reader: reader) {
                copy(example)
                selected = nil
            }
        }
        .sheet(isPresented: $showingHelp) { HelpSheet(automaticReading: $automaticReading) }
        .onChange(of: phase) { next in
            if next != .active { reader.stop() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.voiceOverStatusDidChangeNotification)) { _ in
            reader.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.announcementDidFinishNotification)) {
            reader.finished($0)
        }
        .onDisappear { reader.stop() }
        .task(id: notice?.id) {
            guard let current = notice else { return }
            do {
                try await Task.sleep(nanoseconds: 2_000_000_000)
            } catch { return }
            if notice?.id == current.id { notice = nil }
        }
    }

    private func content(at now: Date) -> some View {
        let latest = examples.first { $0.expires > now }
        let others = examples.filter { $0.id != latest?.id }
        let hasExpired = examples.contains { $0.expires <= now }

        return ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                header
                if let latest {
                    mainCard(latest, now: now)
                } else {
                    emptyState
                }
                if !others.isEmpty {
                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            Text(latest == nil ? "验证码记录" : "其他验证码")
                                .font(.headline).foregroundColor(Ink.pine)
                                .accessibilityAddTraits(.isHeader)
                            if !typeSize.isAccessibilitySize && others.contains(where: { $0.expires > now }) {
                                Text("点名称放大").font(.caption).foregroundColor(Ink.secondary)
                                    .lineLimit(1).minimumScaleFactor(0.85)
                                    .accessibilityHidden(true)
                            }
                            Spacer(minLength: 0)
                            Button {
                                let time = Date()
                                examples.removeAll { $0.expires <= time }
                                reader.status("过期记录已清除。", enqueue: true)
                            } label: {
                                Text("清除过期").frame(minWidth: 44, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .font(.subheadline.weight(.medium))
                            .disabled(!hasExpired)
                        }
                        VStack(spacing: 0) {
                            ForEach(others) { entry in
                                if entry.id != others.first?.id {
                                    Divider().padding(.horizontal, 16)
                                }
                                row(entry, now: now)
                            }
                        }
                        .modifier(ReadingSurface())
                    }
                }
                Button { reader.stop(); showingHelp = true } label: {
                    VStack(spacing: 6) {
                        Label("仅用模拟数据，不读取短信", systemImage: "lock.fill")
                            .font(.footnote).foregroundColor(Ink.secondary)
                        Text("旁白设置与使用帮助").font(.subheadline.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(Rectangle()).multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: 530)
            .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 25)
            .frame(maxWidth: .infinity)
        }
        .background { SeaBackground() }
    }

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                title.fixedSize()
                Spacer(minLength: 0)
                tools.fixedSize()
            }
            VStack(alignment: .leading, spacing: 6) {
                title
                tools
            }
        }
    }

    private var title: some View {
        HStack(spacing: 8) {
            Text("验证码").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
            Text("演示").font(.caption.weight(.semibold))
                .padding(.horizontal, 8).padding(.vertical, 5)
                .background(Ink.pale, in: Capsule())
        }
        .foregroundColor(Ink.pine)
    }

    private var tools: some View {
        ToolCluster {
            HStack(spacing: 10) {
                Button {
                    reader.stop()
                    hidden.toggle()
                    notice = nil
                    reader.status(hidden ? "已隐藏所有模拟码，停止读码。" : "已显示模拟码。可选择听码。")
                } label: {
                    Image(systemName: hidden ? "eye.slash" : "eye")
                        .font(.title3.weight(.medium)).frame(minWidth: 46, minHeight: 46)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .modifier(ToolSurface())
                .accessibilityLabel(hidden ? "显示全部验证码" : "隐藏全部验证码")
                Menu {
                    ForEach(Service.allCases) { service in
                        Button(service.rawValue) { receive(service) }
                            .accessibilityLabel("\(service.spokenName)，\(service.purpose)")
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "plus")
                        Text("模拟接收").multilineTextAlignment(.center)
                    }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 15).frame(minHeight: 46)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .modifier(ToolSurface())
                .accessibilityLabel("模拟接收")
                .accessibilityHint("选择一个服务，试听新模拟码")
            }
            .foregroundStyle(Ink.pine)
        }
    }



    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray").font(.largeTitle).foregroundColor(Ink.teal)
            Text(examples.isEmpty ? "暂无验证码" : "验证码均已过期").font(.title2.bold())
            Text("点「模拟接收」选择一个服务，试试新验证码。").font(.body).foregroundColor(Ink.secondary)
        }
        .multilineTextAlignment(.center)
        .foregroundColor(Ink.pine)
        .padding(24).frame(maxWidth: .infinity)
        .modifier(ReadingSurface())
    }

    private func mainCard(_ entry: Example, now: Date) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 8))
        return VStack(spacing: 18) {
            layout {
                Button {
                    reader.stop()
                    selected = entry
                } label: {
                    HStack(spacing: 12) {
                        Badge(service: entry.service)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.service == .unknown ? "来源不明" : entry.service.rawValue + "的验证码").font(.title3.bold())
                            Text(entry.service.purpose).font(.subheadline).foregroundColor(.white)
                        }
                        .multilineTextAlignment(.leading)
                    }
                    .foregroundColor(.white)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(entry.service.spokenName)，\(entry.service.purpose)")
                .accessibilityHint("放大查看模拟验证码和短信")
                .frame(maxWidth: .infinity, alignment: .leading)
                Dial(example: entry, now: now, onPine: true)
            }
            LargeDigits(example: entry, hidden: hidden)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.22), radius: 4, y: 1)
            VStack(spacing: 10) {
                ListenButtons(reader: reader, example: entry, hidden: hidden, onCard: true)
                copyButton(entry, large: true)
            }
        }
        .padding(21)
        .background(CardBackground())
    }

    private func row(_ entry: Example, now: Date) -> some View {
        let expired = entry.expires <= now
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 7))
        return layout {
            Button {
                reader.stop()
                selected = entry
            } label: {
                HStack(spacing: 11) {
                    Badge(service: entry.service)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.service.rawValue)
                            .font(.body.weight(.semibold))
                            .foregroundColor(expired ? Ink.secondary : Ink.pine)
                        if expired {
                            Text("已过期").font(.subheadline).foregroundColor(Ink.secondary)
                        } else {
                            Text(entry.display(hidden: hidden))
                                .font(.system(.title, design: .rounded).bold().monospacedDigit())
                                .foregroundColor(Ink.pine).lineLimit(1).minimumScaleFactor(0.55)
                                .accessibilityLabel(entry.voiceLabel(hidden: hidden, at: now))
                        }
                    }
                    .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(expired || hidden ? entry.service.spokenName + "，" + entry.voiceLabel(hidden: hidden, at: now) : entry.voiceLabel(hidden: false, at: now))
            .accessibilityHint("放大查看模拟验证码和短信")
            .accessibilityAction(named: Text("听码")) {
                guard !hidden, !expired else { reader.status(entry.voiceLabel(hidden: hidden, at: Date())); return }
                reader.read(entry, slow: false)
            }
            .accessibilityAction(named: Text("分组慢读")) {
                guard !hidden, !expired else { reader.status(entry.voiceLabel(hidden: hidden, at: Date())); return }
                reader.read(entry, slow: true)
            }
            if !expired {
                VStack(spacing: 4) {
                    Dial(example: entry, now: now, onPine: false)
                    copyButton(entry, large: false)
                }
                .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 13)
    }

    private func copyButton(_ entry: Example, large: Bool) -> some View {
        let success = notice?.exampleID == entry.id
        let action = large ? "复制验证码" : "复制"
        let confirmation = large ? "已复制，回原页面粘贴" : "已复制"
        return Button {
            copy(entry)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: hidden ? "eye.slash" : success ? "checkmark" : "doc.on.doc")
                Text(hidden ? "已隐藏" : success ? confirmation : action)
                    .multilineTextAlignment(.center)
            }
            .font(large ? .headline : .subheadline.weight(.semibold))
            .foregroundStyle(large ? Ink.onMint : Ink.teal)
            .frame(minWidth: large ? 80 : 58, maxWidth: large ? .infinity : nil, minHeight: 44)
            .contentShape(Capsule())
        }
        .modifier(CopyStyle(primary: large))
        .disabled(hidden)
        .accessibilityLabel("\(entry.service.spokenName) \(hidden ? "已隐藏" : "复制验证码")")
    }



    private func receive(_ service: Service) {
        let next = !alternates.contains(service)
        if next { alternates.insert(service) } else { alternates.remove(service) }
        let sample = Example(service: service, alternate: next, received: Date())
        examples = Example.replaced(in: examples, by: sample)
        reader.received(sample, enabled: automaticReading, hidden: hidden)
        notice = nil
    }

    private func copy(_ entry: Example) {
        let now = Date()
        guard !hidden, entry.expires > now, examples.contains(where: { $0.id == entry.id }) else { return }
        let deadline = min(now.addingTimeInterval(60), entry.expires)
        UIPasteboard.general.setItems(
            [[UTType.utf8PlainText.identifier: entry.digits]],
            options: [.localOnly: true, .expirationDate: deadline]
        )
        notice = CopyNotice(exampleID: entry.id)
        reader.stop()
        reader.status("\(entry.service.spokenName)的模拟验证码已复制，可回原页面粘贴。", enqueue: true)
    }
}

private struct ExampleSheet: View {
    let example: Example
    let hidden: Bool
    @ObservedObject var reader: DemoVoice
    let onCopy: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 12) {
                        Badge(service: example.service)
                        Text(example.service.rawValue).font(.title2.bold()).foregroundColor(Ink.pine)
                            .accessibilityLabel(example.service.spokenName)
                            .accessibilityAddTraits(.isHeader)
                    }
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let expired = example.expires <= context.date
                        let value = expired ? "（已过期）" : example.display(hidden: hidden)
                        let message = example.service == .unknown
                            ? "验证码为 \(value)，5 分钟内有效。来源和用途不明，请勿向他人透露。"
                            : "【\(example.service.rawValue)】您的\(example.service.purpose)验证码为 \(value)，5 分钟内有效。请勿向他人透露。"
                        VStack(spacing: 16) {
                            if !expired && !hidden {
                                VStack(spacing: 8) {
                                    Text(example.service.purpose).font(.headline)
                                    LargeDigits(example: example, hidden: false)
                                    Dial(example: example, now: context.date, onPine: false)
                                }
                                .foregroundColor(Ink.pine)
                                .padding(16).frame(maxWidth: .infinity)
                                .modifier(ReadingSurface(radius: 26))
                                ListenButtons(reader: reader, example: example, hidden: false, onCard: false)
                                Button(action: onCopy) {
                                    Label("复制验证码", systemImage: "doc.on.doc")
                                        .font(.headline).foregroundColor(Ink.onMint)
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                }
                                .modifier(CopyStyle(primary: true))
                                .accessibilityLabel("复制\(example.service.spokenName)的模拟验证码")
                            }
                            Text(message)
                                .font(.title3).lineSpacing(6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .accessibilityLabel(expired || hidden ? example.voiceLabel(hidden: hidden, at: context.date) : "示例有效期五分钟，请勿告诉他人。")
                        }
                    }
                    Text("此处仅为演示。短信署名只能作为提示，不能证明发送方身份。")
                        .font(.subheadline).foregroundColor(Ink.secondary)
                }
                .padding(20)
            }
            .navigationTitle("模拟短信")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: Ink.donePlacement) {
                    Button("完成") { dismiss() }.accessibilityLabel("完成并返回")
                }
            }
        }
        .tint(Ink.teal)
        .presentationDetents([.fraction(0.76), .large])
        .presentationDragIndicator(.visible)
    }
}

private struct HelpSheet: View {
    @Binding var automaticReading: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("听验证码").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Toggle("旁白自动读出新模拟码", isOn: $automaticReading)
                        .tint(Color(red: 0.01, green: 0.45, blue: 0.35))
                    Text("开启系统旁白，返回首页选择「模拟接收」，再选「听码练习」。旁白会依次读出服务、用途和每一位数字。关闭自动读码后只提醒来源。")
                    Text("「听码」按位重读，「慢读」分成前后两组。旁白语速由系统控制。滑到列表中的服务后，可通过旁白的「操作」转子选择重听或慢读。")
                    Text("外放时身边的人也能听到。请在私密环境试听。隐藏时不读数字。")
                    Divider()
                    Text("验证码怎么用").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text("验证码是一串临时数字，用来确认是你本人在操作。先找你刚用过的服务，再点名称放大。")
                    Text("点「复制验证码」，回到刚才的页面，按住验证码输入框，选「粘贴」。演示里的数字不能用来登录。")
                    Text("没申请过的码不用管。不要把验证码发给别人。")
                    Divider()
                    Text("原型隐私说明").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text("所有服务、用途和数字均为预设示例。本原型不访问短信，不读取剪贴板，不联网，也不收集或分享个人信息。")
                    Text("点复制会替换原来的剪贴板内容。写入的只是模拟数字，仅限本机，最多保留 60 秒，且不会超过示例的有效期。")
                    Text("列表只在内存中保留，重新启动进程后会恢复初始示例。")
                }
                .foregroundColor(Ink.pine).font(.body).lineSpacing(5)
                .frame(maxWidth: .infinity, alignment: .leading).padding(20)
            }
            .navigationTitle("帮助与隐私")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: Ink.donePlacement) {
                    Button("完成") { dismiss() }.accessibilityLabel("完成并返回")
                }
            }
        }
        .tint(Ink.teal)
    }
}
