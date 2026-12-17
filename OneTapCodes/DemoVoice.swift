import SwiftUI
import UIKit
import AVFoundation

/// Only reads the built-in examples. VoiceOver owns speech while it is enabled.
@MainActor
final class DemoVoice: ObservableObject {
    private let synth = AVSpeechSynthesizer()
    private var upcoming: Task<Void, Never>?
    private var endGuard: Task<Void, Never>?
    private var currentAnnouncement: String?
    private var speakingExample: UUID?
    @Published private(set) var localPlayback: UUID?
    private(set) var slowPlayback = false

    private var foreground: Bool { UIApplication.shared.applicationState == .active }
    private var hasVO: Bool { UIAccessibility.isVoiceOverRunning }

    func stop() {
        upcoming?.cancel()
        upcoming = nil
        endGuard?.cancel()
        endGuard = nil
        currentAnnouncement = nil
        speakingExample = nil
        if synth.isSpeaking || synth.isPaused { synth.stopSpeaking(at: .immediate) }
        localPlayback = nil
    }

    func status(_ message: String, enqueue: Bool = false) {
        guard hasVO, foreground else { return }
        let text = NSAttributedString(string: message, attributes: [
            .accessibilitySpeechLanguage: "zh-CN",
            .accessibilitySpeechQueueAnnouncement: NSNumber(value: enqueue),
            .accessibilitySpeechPunctuation: NSNumber(value: false)
        ])
        UIAccessibility.post(notification: .announcement, argument: text)
    }

    func received(_ example: Example, enabled: Bool, hidden: Bool) {
        stop()
        guard hasVO else { return }
        // Let the system menu close. A newer selection invalidates this pending request.
        upcoming = Task { [weak self] in
            do { try await Task.sleep(nanoseconds: 500_000_000) } catch { return }
            guard let self = self, !Task.isCancelled, self.hasVO, self.foreground,
                  example.expires > Date() else { return }
            self.upcoming = nil
            if hidden {
                self.status("收到新的模拟验证码。数字已隐藏。")
            } else if !enabled {
                self.status("\(example.service.spokenName)有新模拟码。选择听码可重听。")
            } else {
                self.read(example, slow: false)
            }
        }
    }

    func read(_ example: Example, slow: Bool) {
        let shouldStop = localPlayback == example.id && slow == slowPlayback
        stop()
        let now = Date()
        guard !shouldStop, foreground, example.expires > now else { return }
        let message = example.voiceLabel(hidden: false, at: now, slow: slow)
        speakingExample = example.id
        if hasVO {
            currentAnnouncement = message
            status(message)
        } else {
            // Only a deliberate tap starts local speech without a screen reader.
            let utterance = AVSpeechUtterance(string: message)
            utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (slow ? 0.72 : 0.93)
            slowPlayback = slow
            localPlayback = example.id
            synth.speak(utterance)
        }
        endGuard = Task { [weak self] in
            var polls = 0
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 200_000_000) } catch { return }
                guard let self = self, self.speakingExample == example.id else { return }
                polls += 1
                if !self.foreground { self.stop(); return }
                if Date() >= example.expires {
                    self.stop()
                    self.status("这条模拟验证码已过期。")
                    return
                }
                if self.localPlayback != nil && polls > 5 && !self.synth.isSpeaking {
                    self.stop()
                    return
                }
                if polls >= 225 { self.stop(); return }
            }
        }
    }

    func finished(_ note: Notification) {
        guard let spoken = note.userInfo?[UIAccessibility.announcementStringValueUserInfoKey] as? String,
              spoken == currentAnnouncement else { return }
        // Both interruption and completion release tracking. Never resume without a new action.
        stop()
    }
}

/// The same replay controls are available on the main card and the detail sheet.
struct ListenButtons: View {
    @ObservedObject var reader: DemoVoice
    let example: Example
    let hidden: Bool
    var onCard: Bool
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        let layout = size.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            listen(slow: false)
            listen(slow: true)
        }
    }

    private func listen(slow: Bool) -> some View {
        let playing = reader.localPlayback == example.id && reader.slowPlayback == slow
        let title = playing ? "停止" : slow ? "慢读" : "听码"
        let symbol = playing ? "stop.fill" : slow ? "tortoise.fill" : "speaker.wave.2.fill"
        return Button {
            guard !hidden, example.expires > Date() else { return }
            reader.read(example, slow: slow)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: symbol).accessibilityHidden(true)
                Text(title)
            }
            .font(.body.weight(.semibold))
            .foregroundColor(onCard ? .white : .primary)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(onCard ? Color(red: 0.02, green: 0.25, blue: 0.24) : Color(uiColor: .secondarySystemBackground), in: Capsule())
            .overlay(Capsule().strokeBorder((onCard ? Color.white : Color.primary).opacity(0.34)))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(hidden)
        .opacity(hidden ? 0.6 : 1)
        .accessibilityLabel(playing ? "停止朗读" : "\(title)，\(example.service.spokenName)")
        .accessibilityHint(hidden ? "请先显示验证码" : slow ? "分前后两组，逐位重听" : "朗读服务、用途和每一位数字")
    }
}
