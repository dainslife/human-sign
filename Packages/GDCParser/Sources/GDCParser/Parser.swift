import Foundation

public struct ParsedRecord: Equatable, Sendable {
    /// 절제 항목 (잔여 문자열 — 사전 정규화 없음: 원문 어휘를 그대로 보존)
    public let item: String?
    /// 선언 금액. nil = 금액 미기재 기록(왁뿌볼류 — 공식 기록, 진행에 0 기여)
    public let amount: Int?

    public init(item: String?, amount: Int?) {
        self.item = item
        self.amount = amount
    }
}

/// 파서의 역할은 저장 강제가 아니라 프리필 (설계서 §3). 실패 개념 없음 — 원문은 호출자가 `rawText`로 보존.
public func parse(_ raw: String) -> ParsedRecord {
    let match = AmountRule.match(raw)

    // 금액 표기가 차지한 범위만 정확히 절제 — 항목의 다른 숫자는 생존 ("2002 관람", "51 몽키").
    // 이전에는 모든 토큰의 숫자를 무차별 탈각해 항목명의 숫자를 먹었다 (2026-10-30 사용자 실측 2건으로 원인 수리).
    var residual = excising(raw, match.ranges)
    var tokens = residual
        .split(whereSeparator: { $0.isWhitespace })
        .map { $0.trimmingCharacters(in: .punctuationCharacters) }   // "오늘 참은 것:" → "오늘 참은 것"
        .filter { !$0.isEmpty }
    residual = ""

    // 수량 토큰 통폐제 ("500ml", "4캔에") — 숫자+단위는 항목 정보가 아니라 양이다
    tokens = tokens.filter { !isQuantity($0) }

    var kept: [String] = []
    var skipNext = false
    for token in tokens {
        if skipNext { skipNext = false; continue }        // 부정 접사("안 먹음")는 다음 토큰과 함께 절제군
        if token == "안" || token == "않" {
            skipNext = true
            continue
        }
        if isUtterNoise(token) || isParticleNoise(token) || isVerb(token) { continue }
        kept.append(token)
    }

    let item = kept.isEmpty ? nil : kept.joined(separator: " ")
    return ParsedRecord(item: item, amount: match.amount)
}

private func excising(_ raw: String, _ ranges: [Range<String.Index>]) -> String {
    guard !ranges.isEmpty else { return raw }
    var s = raw
    for r in ranges.sorted(by: { $0.lowerBound > $1.lowerBound }) {
        s.removeSubrange(r)
    }
    return s
}

/// 사전: 잡음(정확 일치) — 상대일자 토큰·통화 잔재·가치 연어 독립형("어치") 등
private let noiseTokens: Set<String> = [
    "오늘", "어제", "그제", "모레", "내일", "것", "일", "₩", "대신", "말고",
    "짜리", "어치",
]

/// 사전: 잡음 어미(토큰 끝이 이것으로 끝나면 토큰 교체) — 수량·단위·통화 어미
private let noiseSuffixes: Set<String> = [
    "원", "만", "천", "백", "십", "만원", "천원", "백원", "십원",
    "캔", "갑", "병", "팩", "개", "잔", "통", "박스", "세트", "그릇", "판", "ml",
]

/// 수량 단위 — "숫자+단위"로 시작하는 토큰 전체는 수량 ("500ml", "4캔에")
private let quantityUnits: [String] = [
    "캔", "갑", "병", "팩", "개", "잔", "통", "박스", "세트", "그릇", "판", "ml", "L",
]

/// 조사 — 단위 뒤에 붙어 노이즈 판정을 놓치게 하는 것 ("4캔에"). 긴 것부터 시도.
private let particles: [String] = ["에서", "으로", "에", "을", "를", "은", "는", "이", "가", "와", "과", "의"]

private func isUtterNoise(_ token: String) -> Bool {
    noiseTokens.contains(token) || noiseSuffixes.contains { token.suffix($0.count) == $0 }
}

/// 보수 규칙: 조사를 떼었을 때 노이즈일 때만 소거 판정 — 원문 토큰은 절대 변형하지 않는다
private func isParticleNoise(_ token: String) -> Bool {
    particles.contains { token.hasSuffix($0) && isUtterNoise(String(token.dropLast($0.count))) }
}

private func isQuantity(_ token: String) -> Bool {
    let digits = token.prefix { $0.isNumber || $0 == "," }
    guard !digits.isEmpty, digits.count < token.count else { return false }   // 순수 숫자 토큰은 수량이 아니다 ("51", "2002")
    let rest = token.dropFirst(digits.count)
    return quantityUnits.contains { rest.hasPrefix($0) }
}

/// 사전: 절제 동사 어근(부분 문자열 매칭)
private let verbRoots: [String] = [
    "참", "아낌", "아꼈", "제낌", "제끼", "거름", "걷기", "거절", "멈출", "안샀", "안사",
]

/// 사전: 동사 복합(부분 문자열 매칭 — 띄어쓰기 없이 붙은 부정 표기)
private let verbCompounds: [String] = ["연장안함", "구독안함", "안함", "않함", "않았", "안했"]

private func isVerb(_ token: String) -> Bool {
    verbRoots.contains { token.contains($0) } || verbCompounds.contains { token.contains($0) }
}
