import SwiftUI
import SwiftData
import GDCParser

struct GoalCardView: View {
    let goal: Goal
    let records: [Record]

    /// 파생값 저장 금지 — 전부 계산 (설계서 §2)
    private var total: Int { records.map { $0.amount ?? 0 }.reduce(0, +) }
    private var info: ProgressInfo { progress(total: total, target: goal.targetAmount) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(goal.title) \(info.fractionText)개")       // 환산 밴드 — "아이폰 0.31개"
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .contentTransition(.numericText())
                .animation(.default, value: info.fractionText)
            Text("총 \(total.formatted())원을 덜 썼다")          // 사실 나열 — 어휘 규약 준수
                .foregroundStyle(.secondary)
            ProgressView(value: info.ratio)                     // 기록 저장마다 애니메이션 (§4)
                .tint(.primary)
                .animation(.spring(duration: 0.4), value: info.ratio)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.fill.quaternary, in: .rect(cornerRadius: 24))
        .padding(.horizontal)
    }
}
