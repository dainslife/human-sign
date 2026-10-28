import XCTest
@testable import GDCParser

final class PrefillTests: XCTestCase {
    func testHistoryPrefill() {
        let history: [(item: String?, amount: Int?)] = [
            ("넷플릭스", nil),
            ("맥주", 10_000),
            (nil, 5_000),
            ("맥주", nil),
            ("넷플릭스", 14_900),
        ]
        // 최근(끝) 일치의 첫 non-nil 금액
        XCTAssertEqual(suggestAmount(item: "넷플릭스", history: history), 14_900)
        // 일치하되 최근 행이 nil이면 더 앞의 non-nil로 폴백
        XCTAssertEqual(suggestAmount(item: "맥주", history: history), 10_000)
        // 항목 미지정 과거 기록의 금액은 절대 제안하지 않음
        XCTAssertNil(suggestAmount(item: "목표 없는 기록", history: history))
        // 쿼리 자체가 항목 없음 → nil
        XCTAssertNil(suggestAmount(item: nil, history: history))
    }
}
