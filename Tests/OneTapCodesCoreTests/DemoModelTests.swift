import Foundation
import XCTest
@testable import OneTapCodesCore

final class DemoModelTests: XCTestCase {
    private let start = Date(timeIntervalSinceReferenceDate: 100_000)

    func testInitialExamplesHaveFixedOrderAndOneExpiredItem() {
        let examples = Example.initial(start: start)
        XCTAssertEqual(examples.map(\.service), [.local, .ninghai, .rail, .mail])
        XCTAssertEqual(examples.map { $0.remaining(at: start) }, [282, 198, 95, 0])
        XCTAssertEqual(Set(examples.map(\.id)).count, examples.count)
    }

    func testRemainingTimeRoundsUpAndClampsAtBothEnds() {
        let item = Example(service: .local, alternate: false, received: start)
        XCTAssertEqual(item.remaining(at: start.addingTimeInterval(-1)), 300)
        XCTAssertEqual(item.remaining(at: start), 300)
        XCTAssertEqual(item.remaining(at: start.addingTimeInterval(1.25)), 299)
        XCTAssertEqual(item.remaining(at: start.addingTimeInterval(299.75)), 1)
        XCTAssertEqual(item.remaining(at: start.addingTimeInterval(300)), 0)
        XCTAssertEqual(item.remaining(at: start.addingTimeInterval(301)), 0)
    }

    func testReplacementRemovesEveryOldMatchAndPreservesOtherRows() {
        let initial = Example.initial(start: start)
        let duplicate = Example(service: .ninghai, alternate: false, received: start)
        let newest = Example(service: .ninghai, alternate: true, received: start)
        let updated = Example.replaced(in: initial + [duplicate], by: newest)
        XCTAssertEqual(updated.map(\.service), [.ninghai, .local, .rail, .mail])
        XCTAssertEqual(updated.first?.id, newest.id)
        XCTAssertEqual(updated.dropFirst().map(\.id), initial.filter { $0.service != .ninghai }.map(\.id))
        XCTAssertEqual(Example.replaced(in: updated, by: newest).map(\.id), updated.map(\.id))
    }

    func testNewServiceIsFirstEvenInAnEmptyList() {
        let newest = Example(service: .unknown, alternate: false, received: start)
        let initial = Example.initial(start: start)
        XCTAssertEqual(Example.replaced(in: [], by: newest).map(\.id), [newest.id])
        XCTAssertEqual(Example.replaced(in: initial, by: newest).map(\.id), [newest.id] + initial.map(\.id))
        XCTAssertEqual(newest.service.purpose, "请核实用途")
    }

    func testFourAndSixDigitExamplesKeepLeadingZeroesInTextAndSpeech() {
        let short = Example(service: .rail, alternate: false, received: start)
        let long = Example(service: .ninghai, alternate: true, received: start)
        XCTAssertEqual(short.display(hidden: false), "08 46")
        XCTAssertEqual(short.spoken(hidden: false), "验证码 0 8 4 6")
        XCTAssertEqual(long.display(hidden: false), "075 318")
        XCTAssertEqual(long.spoken(hidden: false), "验证码 0 7 5 3 1 8")
    }

    func testAllPresetsMaskBothDisplayAndSpeech() {
        for service in Service.allCases {
            XCTAssertNotEqual(service.example(alternate: false), service.example(alternate: true))
            for alternate in [false, true] {
                let item = Example(service: service, alternate: alternate, received: start)
                XCTAssertEqual(item.display(hidden: true), service == .rail ? "•• ••" : "••• •••")
                XCTAssertEqual(item.spoken(hidden: true), "验证码已隐藏")
            }
        }
    }

    func testSpokenServiceNamesReadEachDigitSeparately() {
        XCTAssertEqual(Service.local.spokenName, "五八同城")
        XCTAssertEqual(Service.ninghai.spokenName, "宁海在线")
        XCTAssertEqual(Service.rail.spokenName, "铁路一二三零六")
        XCTAssertEqual(Service.mail.spokenName, "网易邮箱")
        XCTAssertEqual(Service.unknown.spokenName, "来源不明")
        XCTAssertEqual(Service.practice.spokenName, "听码练习")
    }

    func testSixDigitVoiceLabelKeepsLeadingZeroAndGroupsByThree() {
        let item = Example(service: .ninghai, alternate: true, received: start)
        XCTAssertEqual(item.voiceLabel(hidden: false, at: start),
                       "宁海在线，发布房源。六位模拟验证码。零、七、五。三、一、八。")
        XCTAssertEqual(item.voiceLabel(hidden: false, at: start, slow: true),
                       "宁海在线，发布房源。六位模拟验证码。前面三位，零。七。五。后面三位，三。一。八。")
    }

    func testFourDigitVoiceLabelGroupsByTwo() {
        let item = Example(service: .rail, alternate: false, received: start)
        XCTAssertEqual(item.voiceLabel(hidden: false, at: start),
                       "铁路一二三零六，身份验证。四位模拟验证码。零、八。四、六。")
        XCTAssertEqual(item.voiceLabel(hidden: false, at: start, slow: true),
                       "铁路一二三零六，身份验证。四位模拟验证码。前面两位，零。八。后面两位，四。六。")
    }

    func testPracticePreservesRepeatedDigitsAcrossGroupBoundary() {
        let first = Example(service: .practice, alternate: true, received: start)
        let second = Example(service: .practice, alternate: false, received: start)
        XCTAssertEqual(first.digits, "007711")
        XCTAssertEqual(second.digits, "880022")
        XCTAssertEqual(first.voiceLabel(hidden: false, at: start),
                       "听码练习，重复数字。六位模拟验证码。零、零、七。七、一、一。")
        XCTAssertEqual(first.voiceLabel(hidden: false, at: start, slow: true),
                       "听码练习，重复数字。六位模拟验证码。前面三位，零。零。七。后面三位，七。一。一。")
        XCTAssertEqual(second.voiceLabel(hidden: false, at: start),
                       "听码练习，重复数字。六位模拟验证码。八、八、零。零、二、二。")
    }

    func testUnknownServiceAsksForVerificationBeforeSpeaking() {
        let item = Example(service: .unknown, alternate: true, received: start)
        for slow in [false, true] {
            let label = item.voiceLabel(hidden: false, at: item.expires.addingTimeInterval(-0.25), slow: slow)
            XCTAssertTrue(label.hasPrefix("来源不明，请先核实来源和用途。"))
        }
    }

    func testHiddenAndExpiredLabelsOmitDigitsAndLengthForEveryPreset() {
        for service in Service.allCases {
            for alternate in [false, true] {
                let item = Example(service: service, alternate: alternate, received: start)
                for slow in [false, true] {
                    XCTAssertEqual(item.voiceLabel(hidden: true, at: start, slow: slow), "模拟验证码已隐藏。")
                    XCTAssertEqual(item.voiceLabel(hidden: false, at: item.expires, slow: slow), "模拟验证码已过期。")
                    XCTAssertEqual(item.voiceLabel(hidden: true, at: item.expires.addingTimeInterval(1), slow: slow),
                                   "模拟验证码已过期。")
                }
            }
        }
    }
}
