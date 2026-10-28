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
    let amount = AmountRule.parse(raw)

    var tokens = raw
        .split(whereSeparator: { $0.isWhitespace })
        .map { $0.trimmingCharacters(in: .punctuationCharacters) }   // "오늘 참은 것:" → "오늘 참은 것"
        .filter { !$0.isEmpty }

    // 금액이 추출된 경우: 토큰에서 숫자 껍질 제거 ("2만원"→"만원", "1400원"→"원", "4500"→"")
    if amount != nil {
        tokens = tokens.map { $0.filter { !($0.isNumber || $0 == ",") } }
            .filter { !$0.isEmpty }
    }

    var kept: [String] = []
    var skipNext = false
    for token in tokens {
        if skipNext { skipNext = false; continue }        // 부정 접사("안 먹음")는 다음 토큰과 함께 절제군
        if token == "안" || token == "않" {
            skipNext = true
            continue
        }
        if isUtterNoise(token) || isVerb(token) { continue }
        kept.append(token)
    }

    let item = kept.isEmpty ? nil : kept.joined(separator: " ")
    return ParsedRecord(item: item, amount: amount)
}

/// 사전: 잡음(정확 일치) — 상대일자 토큰·통화 잔재 등
private let noiseTokens: Set<String> = [
    "오늘", "어제", "그제", "모레", "내일", "것", "일", "₩", "대신", "말고",
]

/// 사전: 잡음 어미(토큰 끝이 이것으로 끝나면 토큰 교체) — 수량·단위·통화 어미
private let noiseSuffixes: Set<String> = [
    "원", "만", "천", "백", "십", "만원", "천원", "백원", "십원",
    "캔", "갑", "병", "팩", "개", "잔", "통", "박스", "세트", "그릇", "판", "ml",
]

private func isUtterNoise(_ token: String) -> Bool {
    noiseTokens.contains(token) || noiseSuffixes.contains { token.suffix($0.count) == $0 }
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
