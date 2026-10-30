import SwiftUI
import SwiftData
import GDCParser

struct RootView: View {
    /// 진행 중 목표만 — 완성 목표는 아카이브(Task 11)
    @Query(filter: #Predicate<Goal> { $0.completedAt == nil }) private var activeGoals: [Goal]
    @Query(sort: \Record.createdAt, order: .reverse) private var records: [Record]
    @State private var showLog = false
    /// 첫 런치에서 목표가 없으면 새 Goal 시트를 곧바로 띄운다 (판정: 스펙 공백 — §6 시트 재사용)
    @State private var showNewGoal = true

    var body: some View {
        if let goal = activeGoals.first {
            content(goal)
        } else {
            goalless
        }
    }

    private func content(_ goal: Goal) -> some View {
        let goalRecords = records.filter { $0.goal == goal }    // 토이 앱 규모 — 클라이언트 필터
        return NavigationStack {
            VStack(spacing: 0) {
                GoalCardView(goal: goal, records: goalRecords)
                Spacer()
                Button { showLog = true } label: {
                    Label("기록", systemImage: "plus.circle")
                        .font(.title3.weight(.semibold))
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 40)
            }
            .sheet(isPresented: $showLog) {
                LogSheet(goal: goal)
            }
        }
    }

    /// 목표 없는 상태 — 시트 외에는 아무것도 없다. 닫으면 소형 버튼만 (강압 없음)
    private var goalless: some View {
        VStack {
            Spacer()
            Button { showNewGoal = true } label: {
                Image(systemName: "plus")
            }
            .buttonStyle(.bordered)
            Spacer()
        }
        .sheet(isPresented: $showNewGoal) {
            NewGoalSheet()
        }
    }
}
