import Foundation

// All examples, including the listening exercise, are fixed presets.
internal enum Service: String, CaseIterable, Identifiable {
    case local = "58同城"
    case ninghai = "宁海在线"
    case rail = "铁路12306"
    case mail = "网易邮箱"
    case unknown = "来源不明"
    case practice = "听码练习"

    var id: String { rawValue }

    var spokenName: String {
        switch self {
        case .local: return "五八同城"
        case .rail: return "铁路一二三零六"
        case .ninghai, .mail, .unknown, .practice: return rawValue
        }
    }

    var purpose: String {
        switch self {
        case .ninghai: return "发布房源"
        case .local: return "手机号登录"
        case .rail: return "身份验证"
        case .mail: return "登录验证"
        case .unknown: return "请核实用途"
        case .practice: return "重复数字"
        }
    }

    func example(alternate: Bool) -> String {
        switch self {
        case .ninghai: return alternate ? "075318" : "381926"
        case .local: return alternate ? "462805" : "507142"
        case .rail: return alternate ? "1935" : "0846"
        case .mail: return alternate ? "278604" : "643917"
        case .unknown: return alternate ? "060324" : "418207"
        case .practice: return alternate ? "007711" : "880022"
        }
    }
}

internal struct Example: Identifiable {
    let id = UUID()
    let service: Service
    let alternate: Bool
    let received: Date
    var digits: String { service.example(alternate: alternate) }
    var expires: Date { received.addingTimeInterval(300) }

    static func initial(start: Date = Date()) -> [Example] {
        return [
            Example(service: .local, alternate: false, received: start.addingTimeInterval(-18)),
            Example(service: .ninghai, alternate: false, received: start.addingTimeInterval(-102)),
            Example(service: .rail, alternate: false, received: start.addingTimeInterval(-205)),
            Example(service: .mail, alternate: false, received: start.addingTimeInterval(-320))
        ]
    }

    static func replaced(in examples: [Example], by newest: Example) -> [Example] {
        [newest] + examples.filter { $0.service != newest.service }
    }

    func remaining(at date: Date) -> Int {
        let seconds = expires.timeIntervalSince(date)
        return Int(max(0, min(300, seconds)).rounded(.up))
    }

    func display(hidden: Bool) -> String {
        let half = digits.count / 2
        let value = hidden ? String(repeating: "•", count: digits.count) : digits
        return "\(value.prefix(half)) \(value.suffix(half))"
    }

    func spoken(hidden: Bool) -> String {
        hidden ? "验证码已隐藏" : "验证码 " + digits.map { String($0) }.joined(separator: " ")
    }

    func voiceLabel(hidden: Bool, at date: Date, slow: Bool = false) -> String {
        // A service name can itself contain numbers. Suppress it along with the code.
        guard date < expires else { return "模拟验证码已过期。" }
        guard !hidden else { return "模拟验证码已隐藏。" }

        let purpose = service == .unknown ? "请先核实来源和用途" : service.purpose
        let names = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        let sounds = digits.compactMap(\.wholeNumberValue).map { names[$0] }
        let half = sounds.count / 2
        let separator = slow ? "。" : "、"
        let front = sounds.prefix(half).joined(separator: separator)
        let back = sounds.suffix(half).joined(separator: separator)
        let length = sounds.count == 4 ? "四位" : "六位"
        let intro = "\(service.spokenName)，\(purpose)。\(length)模拟验证码。"
        if slow {
            let group = half == 2 ? "两位" : "三位"
            return intro + "前面\(group)，\(front)。后面\(group)，\(back)。"
        }
        return intro + "\(front)。\(back)。"
    }
}
