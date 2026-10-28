import Foundation

/// 진행 계산 — 파생값은 저장하지 않고 여기서만 계산 (설계서 §2·§3).
/// `total`은 호출자가 nil 금액을 0으로 합쳐 전달한다 — 여기서 nil 개념은 없다.
public struct ProgressInfo: Equatable, Sendable {
    /// 0...1 — 100% 초과 입력은 1.0으로 캡
    public let ratio: Double
    /// "아이폰 0.31개"의 숫자 부분("0.31"형, 소수 끝 0 제거)
    public let fractionText: String

    public init(ratio: Double, fractionText: String) {
        self.ratio = ratio
        self.fractionText = fractionText
    }
}

public func progress(total: Int, target: Int) -> ProgressInfo {
    guard target > 0, total > 0 else { return ProgressInfo(ratio: 0, fractionText: "0") }
    let capped = min(1.0, Double(total) / Double(target))
    return ProgressInfo(ratio: capped, fractionText: fractionText(capped))
}

func fractionText(_ ratio: Double) -> String {
    let rounded = (ratio * 100).rounded() / 100              // 소수 3째 자리 반올림 → 2자리
    var s = String(format: "%.2f", rounded)
    while s.hasSuffix("0") { s.removeLast() }                 // "0.30" → "0.3"
    if s.hasSuffix(".") { s.removeLast() }                    // "1.00" → "1"
    return s
}
