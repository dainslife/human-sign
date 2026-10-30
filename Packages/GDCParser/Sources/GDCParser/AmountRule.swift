import Foundation

/// 금액 추출 규칙 — 사전·패턴은 상수 테이블 (설계서 §3).
/// 표기(marked) 근거: ₩ 접두 / '원' 접미 / 한글 단위(만·천·백·십) / 콤마 자릅수 / 가치 연어(짜리·어치).
/// 표기 없는 숫자는 후보에서 제외하되, 유일 후보일 때만 채택 — 복수면 nil.
/// match는 금액이 차지한 범위를 함께 내놓는다 — 파서는 그 범위만 절제하고, 항목의 다른 숫자는 생존한다.
public enum AmountRule {
    /// 가치 연어: 가격 표현 어미 ("1000원짜리", "3천어치") — 금액 체계로 흡수, 항목에 남기지 않는다
    static let valueSuffixes: [String] = ["짜리", "어치"]

    static let unitValues: [Character: Int] = ["만": 10_000, "천": 1_000, "백": 100, "십": 10]

    /// 매치 끝에 가치 연어를 계승한 범위 — "1000원|짜리" → 전체
    static func extended(_ raw: String, _ r: Range<String.Index>) -> Range<String.Index> {
        let rest = raw[r.upperBound...]
        for s in valueSuffixes where rest.hasPrefix(s) {
            return r.lowerBound..<raw.index(r.upperBound, offsetBy: s.count)
        }
        return r
    }

    public static func parse(_ raw: String) -> Int? {
        match(raw).amount
    }

    /// 절제 대상 범위 = 표기 후보 전부(연어 포함) + (표기 없을 때 유일 plain 후보)
    static func match(_ raw: String) -> AmountMatch {
        let commaRun = /[0-9]+(?:,[0-9]+)+/
        let digitRun = /[0-9]+/
        let won = /(?<v>[0-9]+(?:,[0-9]+)?)\s*원/
        let bang = /₩\s*(?<v>[0-9]+(?:,[0-9]+)?)/
        let unit = /(?<v>[0-9]+(?:,[0-9]+)?)?\s*?(?<u>[만천백십])(?:원)?/
        // 단돫 연어형("3000어치") — 원·단위 없이 숫자+짜리/어치만
        let numeral = /(?<v>[0-9]+(?:,[0-9]+)?)(?:짜리|어치)/

        var marked: [(Int, Range<String.Index>)] = []

        for m in raw.matches(of: won) {
            if let v = value(String(m.v)) { marked.append((v, extended(raw, m.range))) }
        }
        for m in raw.matches(of: commaRun) {
            if let v = value(String(m.output)) { marked.append((v, extended(raw, m.range))) }   // 콤마 자릅수도 표기
        }
        for m in raw.matches(of: bang) {
            if let v = value(String(m.v)) { marked.append((v, extended(raw, m.range))) }
        }
        for m in raw.matches(of: numeral) {
            if let v = value(String(m.v)) { marked.append((v, extended(raw, m.range))) }
        }
        for m in raw.matches(of: unit) {
            let factor = unitValues[m.u.first ?? " "] ?? 0
            let range = extended(raw, m.range)
            switch m.v {
            case .some(let digits):
                marked.append(((value(String(digits)) ?? 0) * factor, range))
            case .none where factor > 0:
                marked.append((factor, range))
            case .none:
                break
            }
        }

        // 문자 순서(오른쪽이 최신)로 정정 — 수집 순서(won→unit…)가 아니라 실제 위치가 금액 선정 기준
        marked.sort { $0.1.lowerBound < $1.1.lowerBound }

        let markedRanges = marked.map(\.1)
        var plain: [(Int, Range<String.Index>)] = []
        let commaRanges = raw.matches(of: commaRun).map(\.range)
        for m in raw.matches(of: digitRun) {
            let overlaps = markedRanges.contains { $0.overlaps(m.range) }
                || commaRanges.contains { $0.overlaps(m.range) }
            if !overlaps, let v = value(String(m.output)) { plain.append((v, m.range)) }
        }

        if !marked.isEmpty { return AmountMatch(amount: marked.last!.0, ranges: markedRanges) }
        if plain.count == 1 { return AmountMatch(amount: plain[0].0, ranges: [plain[0].1]) }
        return AmountMatch(amount: nil, ranges: [])
    }

    static func value(_ s: String) -> Int? {
        Int(s
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ""))
    }
}

/// 금액 결정 결과 — 값과 파서가 텍스트에서 절제해야 할 범위
struct AmountMatch {
    let amount: Int?
    let ranges: [Range<String.Index>]
}

/// 설계서 §3 인터페이스: 최상위 `parseAmount` (AmountRule.parse 래퍼)
public func parseAmount(_ raw: String) -> Int? {
    AmountRule.parse(raw)
}
