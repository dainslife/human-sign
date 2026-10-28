import XCTest
import SwiftData
@testable import GDC
@testable import GDCParser

/// 설계서 §2 스키마 + 구현계획 Task 4 — in-memory 컨테이너로 모델 계약을 고정한다.
@MainActor
final class ModelTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext!

    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: Goal.self, Record.self, configurations: config)
        context = ModelContext(container)
    }

    private func makeGoal() -> Goal {
        Goal(title: "아이폰", targetAmount: 1_300_000, icon: nil, startedAt: Date(timeIntervalSince1970: 0), completedAt: nil)
    }

    func testRecordSaveAndFetch() throws {
        let goal = makeGoal()
        context.insert(goal)
        context.insert(Record(goal: goal, rawText: "스벅 아아 4500", item: "스벅 아아", amount: 4500, createdAt: .now, photo: nil))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Record>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched[0].amount, 4500)
        XCTAssertEqual(fetched[0].goal.title, "아이폰")
    }

    func testNilAmountRecordSaves() throws {
        let goal = makeGoal()
        context.insert(goal)
        context.insert(Record(goal: goal, rawText: "왁뿌볼", item: "왁뿌볼", amount: nil, createdAt: .now, photo: nil))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Record>())
        XCTAssertNil(fetched[0].amount)   // nil 기록 = 공식 기록 (금액 미기재)
    }

    func testRawTextPreservedVerbatim() throws {
        let goal = makeGoal()
        context.insert(goal)
        let raw = "  오늘 야식 치킨 2만원 참음!!  "
        context.insert(Record(goal: goal, rawText: raw, item: "야식 치킨", amount: 20_000, createdAt: .now, photo: nil))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Record>())
        XCTAssertEqual(fetched[0].rawText, raw)   // 원문 무변형 보존
    }

    func testNilAmountsContributeZeroToProgress() throws {
        let goal = makeGoal()
        context.insert(goal)
        context.insert(Record(goal: goal, rawText: "왁뿌볼", item: "왁뿌볼", amount: nil, createdAt: .now, photo: nil))
        context.insert(Record(goal: goal, rawText: "파워에이드 제낌", item: "파워에이드", amount: nil, createdAt: .now, photo: nil))
        try context.save()

        // nil 기록만 있어도 NaN·음수 없이 0 — total은 호출자가 nil을 0으로 합쳐 전달
        let total = try context.fetch(FetchDescriptor<Record>()).map { $0.amount ?? 0 }.reduce(0, +)
        let p = progress(total: total, target: goal.targetAmount)
        XCTAssertEqual(p.ratio, 0)
        XCTAssertEqual(p.fractionText, "0")
    }
}
