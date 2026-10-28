import Foundation
import SwiftData

@Model
final class Goal {
    var title: String          // "아이폰"
    var targetAmount: Int      // 1_300_000
    var icon: Data?            // 사진 또는 nil(기본 그림)
    var startedAt: Date
    var completedAt: Date?     // nil = 진행중

    init(title: String, targetAmount: Int, icon: Data?, startedAt: Date, completedAt: Date?) {
        self.title = title
        self.targetAmount = targetAmount
        self.icon = icon
        self.startedAt = startedAt
        self.completedAt = completedAt
    }
}
