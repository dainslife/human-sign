import SwiftUI
import SwiftData
import GDCParser

/// 한 줄 기록 시트 — 파싱 프리뷰·프리필 제안 (설계서 §4: 금액 대기 상태가 곧 폴백).
/// 저장은 LogSheetTests가 직접 걸러보는 계약 함수로부터.
func saveRecord(
    into context: ModelContext,
    goal: Goal,
    raw: String,
    item: String?,
    amount: Int?,
    photo: Data? = nil,
    at date: Date = .now
) throws -> Record {
    let record = Record(goal: goal, rawText: raw, item: item ?? "", amount: amount, createdAt: date, photo: photo)
    context.insert(record)
    try context.save()          // 실패 시 조용히 안 넘어간다 — 호출자에서 입력을 지킨다
    return record
}

struct LogSheet: View {
    let goal: Goal

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    /// 최근순 — suggestAmount의 역순 스캔과 산술적으로 일치
    @Query(sort: \Record.createdAt, order: .reverse) private var records: [Record]
    @State private var text = ""
    @State private var manualAmount: Int?
    @State private var saveError: String?

    var body: some View {
        let parsed = parse(text)
        let suggestion = parsed.amount == nil && manualAmount == nil
            ? suggestAmount(item: parsed.item, history: ownedHistory())
            : nil
        NavigationStack {
            List {
                Section("기록 대기") {
                    TextField("예: 스벅 아아 4500", text: $text, axis: .vertical)
                        .font(.title3.monospaced())
                        .lineLimit(1...4)
                }
                Section {
                    Text("항목: \(parsed.item ?? "-")\n금액: \(parsed.amount.map { $0.formatted() + "원" } ?? "미기재")")
                        .font(.callout.monospaced())
                    if let suggestion {
                        Button("제안 채우기 \(suggestion.formatted())원 (유저 선언값)") { manualAmount = suggestion }
                    }
                    if manualAmount != nil {
                        Text("저장 금액: \(manualAmount!.formatted())원 (제안 탑재)")
                    }
                }
                if let saveError {
                    Section { Text(saveError).foregroundStyle(.red) }   // 저장 실패는 조용히 못 넘어간다
                }
            }
            .navigationTitle("기록")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("닫기") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장", action: commit)
                        .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    /// 이 목표의 기록만 프리필 히스토리로
    private func ownedHistory() -> [(item: String?, amount: Int?)] {
        records.filter { $0.goal == goal }.map { (item: $0.item, amount: $0.amount) }
    }

    private func commit() {
        let parsed = parse(text)
        do {
            try saveRecord(into: context, goal: goal, raw: text, item: parsed.item, amount: parsed.amount ?? manualAmount)
            dismiss()
        } catch {
            saveError = "저장 실패: \(error.localizedDescription) — 입력은 그대로 유지"   // 시트를 열어두어 입력 손실 없게
        }
    }
}
