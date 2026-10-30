import XCTest
import SwiftData
@testable import GDC
@testable import GDCParser

/// 구현계획 Task 7 — 시트의 저장 경로 계약: 원문 무변형 + 파싱 결과 보존 + nil/제안 탑재
@MainActor
final class LogSheetTests: XCTestCase {
    private var context: ModelContext!
    private var goal: Goal!

    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Goal.self, Record.self, configurations: config)
        context = ModelContext(container)
        goal = Goal(title: "아이폰", targetAmount: 1_300_000, icon: nil, startedAt: .now, completedAt: nil)
        context.insert(goal)
    }

    private func lastRecord() throws -> Record? {
        try context.fetch(FetchDescriptor<Record>()).first
    }

    /// #11 접두+콜론 — 파싱부터 저장까지 전체 경로, 원문 무변형 단정
    func testParsedRecordSavesVerbatimRaw() throws {
        let raw = "오늘 참은 것: 포카칩 1400원"
        let p = parse(raw)
        try saveRecord(into: context, goal: goal, raw: raw, item: p.item, amount: p.amount)

        let r = try lastRecord()
        XCTAssertEqual(r?.rawText, raw)        // 원문 무변형 — 파싱이 망가져도 원본은 늘 남는다
        XCTAssertEqual(r?.item, "포카칩")
        XCTAssertEqual(r?.amount, 1400)
    }

    /// #15 왁뿌볼 — nil 기록은 공식 기록
    func testNilAmountSaves() throws {
        let raw = "왁뿌볼"
        let p = parse(raw)
        try saveRecord(into: context, goal: goal, raw: raw, item: p.item, amount: p.amount)

        let r = try lastRecord()
        XCTAssertNil(r?.amount)
        XCTAssertEqual(r?.item, "왁뿌볼")
        XCTAssertEqual(r?.rawText, raw)
    }

    /// 시트의 "제안 채우기" 경로 — 파서 nil에 제안값 탑재해도 원문은 무변형
    func testSuggestedAmountOverlays() throws {
        let raw = "넷플릭스 연장안함"
        let p = parse(raw)
        try saveRecord(into: context, goal: goal, raw: raw, item: p.item, amount: p.amount ?? 14_900)

        let r = try lastRecord()
        XCTAssertEqual(r?.amount, 14_900)
        XCTAssertEqual(r?.rawText, raw)        // 제안 탑재여도 원문은 그대로 — "파서가 금액 못 찾음"의 사실 보존
    }
}
