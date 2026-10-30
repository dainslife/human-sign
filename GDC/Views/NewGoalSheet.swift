import SwiftUI
import SwiftData
import GDCParser

/// 새 목표 — 첫 런치(목표 없음)와 달성 이후("다음엔 뭘 덜 볼까요?", 설계서 §6)에서 같이 쓴다.
struct NewGoalSheet: View {
    var prompt: String = "다음엔 뭘 덜 볼까요?"

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var targetText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(prompt) {
                    TextField("목표 (예: 아이폰)", text: $title)
                    TextField("목표 금액 (예: 130만원)", text: $targetText)
                        .keyboardType(.numberPad)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("설정") { create() }
                        .disabled(!isValid)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
            && (parseAmount(targetText) ?? 0) > 0      // 파서 재사용 — "130만원", "1,300,000" 다받음
    }

    private func create() {
        guard let target = parseAmount(targetText) else { return }
        context.insert(Goal(title: title.trimmingCharacters(in: .whitespaces), targetAmount: target, icon: nil, startedAt: .now, completedAt: nil))
        dismiss()
    }
}
