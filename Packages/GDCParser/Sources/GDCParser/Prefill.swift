import Foundation

/// 히스토리 금액 프리필 — 금액 빈칸을 "유저가 과거에 선언한 금액"으로만 제안 (구현계획 Task 3b).
/// 반환값은 프리필 제안이지 저장 강제가 아니다. 정규화 매칭은 `Item` 테이블 도입(변덕 확장 지도)까지 정확 일치만.
public func suggestAmount(item: String?, history: [(item: String?, amount: Int?)]) -> Int? {
    guard let item else { return nil }
    for entry in history.reversed() {
        guard entry.item == item else { continue }
        if let amount = entry.amount { return amount }     // 최근(뒤) 일치의 첫 non-nil
    }
    return nil
}
