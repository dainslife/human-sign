import Foundation
import SwiftData

@Model
final class Record {
    var goal: Goal
    var rawText: String        // 원문 무변형 보존 — 파싱이 망가져도 원본은 늘 남는다
    var item: String           // 파싱 결과
    var amount: Int?           // 파싱 결과(nil = 금액 미기재 기록, 진행엔 0 기여)
    var createdAt: Date        // 당일 누적의 기준 (일 단위)
    var photo: Data?           // 비필수 사진 — 저장 전 축소 인코딩(긴 변 1024px JPEG)만 DB에.
                               // ponytail: 용량이 체감되면 파일로 컨테이너 분출

    init(goal: Goal, rawText: String, item: String, amount: Int?, createdAt: Date, photo: Data?) {
        self.goal = goal
        self.rawText = rawText
        self.item = item
        self.amount = amount
        self.createdAt = createdAt
        self.photo = photo
    }
}
