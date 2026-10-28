import Foundation

/// 금액 추출 규칙 — 사전·패턴은 상수 테이블 (설계서 §3: 개별 하드코딩 분기 금지).
/// 표기(marked) 근거: ₩ 접두 / '원' 접미 / 한글 단위(만·천·백·십) / 콤마 자릅수.
/// 표기 없는 숫자는 금액 후보에서 제외하되, 유일 후보일 때만 채택한다 — 복수면 지어내지 않고 nil.
public enum AmountRule {
    static let unitValues: [Character: Int] = ["만": 10_000, "천": 1_000, "백": 100, "십": 10]

    public static func parse(_ raw: String) -> Int? {        let commaRun = /[0-9]+(?:,[0-9]+)+/
        let digitRun = /[0-9]+/
        let won = /(?<v>[0-9]+(?:,[0-9]+)?)\s*원/
        let bang = /₩\s*(?<v>[0-9]+(?:,[0-9]+)?)/
        let unit = /(?<v>[0-9]+(?:,[0-9]+)?)?\s*?(?<u>[만천백십])(?:원)?/

        var marked: [Int] = []

        for m in raw.matches(of: won) {
            if let v = value(String(m.v)) { marked.append(v) }
        }
        for m in raw.matches(of: bang) {
            if let v = value(String(m.v)) { marked.append(v) }
        }
        for m in raw.matches(of: unit) {
            let factor = unitValues[m.u.first ?? " "] ?? 0
            switch m.v {
            case .some(let digits):
                marked.append((value(String(digits)) ?? 0) * factor)   // "2만원" → 20000
            case .none where factor > 0:
                marked.append(factor)                                  // "만원" → 10000
            case .none:
                break
            }
        }

        // 콤마 run은 표기 후보; 그 범위에 닿는 단순 숫자 run은 중복이라 제외
        let commaRanges = raw.matches(of: commaRun).map { $0.range }
        for m in raw.matches(of: commaRun) {
            if let v = value(String(m.output)) { marked.append(v) }
        }

        var plain: [Int] = []
        for m in raw.matches(of: digitRun) {
            let insideCommaRun = commaRanges.contains { $0.overlaps(m.range) }
            if !insideCommaRun, let v = value(String(m.output)) { plain.append(v) }
        }

        if !marked.isEmpty { return marked.last }      // 더 뒤(오른쪽) 표기 숫자가 금액
        if plain.count == 1 { return plain[0] }
        return nil                                      // 표기 없는 복수 숫자 — 금액 지어내기 금지
    }

    static func value(_ s: String) -> Int? {
        Int(s.replacingOccurrences(of: ",", with: ""))
    }
}

/// 설계서 §3 인터페이스: 최상위 `parseAmount` (AmountRule.parse 래퍼)
public func parseAmount(_ raw: String) -> Int? {
    AmountRule.parse(raw)
}
