import SwiftUI
import SwiftData

@main
struct GDCApp: App {
    let container: ModelContainer

    init() {
        // App Group 공유 컨테이너 — 위젯(Phase D, Task 10)이 같은 저장소를 읽는다.
        let config = ModelConfiguration(groupContainer: .identifier("group.gdc"))
        container = try! ModelContainer(for: Goal.self, Record.self, configurations: config)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
