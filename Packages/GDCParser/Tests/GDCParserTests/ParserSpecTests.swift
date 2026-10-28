import XCTest
@testable import GDCParser

///단일 진실원: docs/설계서.md §3.2 표 (16케이스) — 여기서 재서술하지 않고 그대로 옮긴다.
final class ParserSpecTests: XCTestCase {
    static let specCases: [(raw: String, item: String?, amount: Int?)] = [
        ("스벅 아아 4500", "스벅 아아", 4500),
        ("담배 두갑 9000원", "담배", 9000),
        ("택시 대신 걷기 5000", "택시", 5000),
        ("맥주 4캔 만원", "맥주", 10_000),
        ("편의점과자2000", "편의점과자", 2000),
        ("오늘 야식 치킨 2만원 참음", "야식 치킨", 20_000),
        ("커피 3천", "커피", 3000),
        ("빵 ₩4000", "빵", 4000),
        ("배달팁 3000원 아낌", "배달팁", 3000),
        ("충동구매 50000", "충동구매", 50000),
        ("오늘 참은 것: 포카칩 1400원", "포카칩", 1400),
        ("감자칩 1000원", "감자칩", 1000),
        ("파워에이드 제낌", "파워에이드", nil),
        ("넷플릭스 연장안함", "넷플릭스", nil),
        ("왁뿌볼", "왁뿌볼", nil),
        ("점심 커피", "점심 커피", nil),
    ]

    func testSpecTable16Cases() {
        for c in Self.specCases {
            let r = parse(c.raw)
            XCTAssertEqual(r.amount, c.amount, "amount — \(c.raw)")
            XCTAssertEqual(r.item, c.item, "item — \(c.raw)")
        }
    }

    func testAmountDecision() {
        XCTAssertEqual(parseAmount("버드와이저 500ml 4캔 8900원"), 8900)   // 500·4는 금액 후보 아님
        XCTAssertNil(parseAmount("버드와이저 500ml 4캔"))                 // 표기 없는 복수 숫자 → 지어내기 금지
        XCTAssertEqual(parseAmount("15000 참"), 15000)
        XCTAssertEqual(parseAmount("15,000 참"), 15000)
        XCTAssertEqual(parseAmount("만원 안 마심"), 10000)
    }
}
