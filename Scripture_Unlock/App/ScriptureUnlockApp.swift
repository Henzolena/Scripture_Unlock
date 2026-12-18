import SwiftData
import SwiftUI

@main
struct ScriptureUnlockApp: App {
    var body: some Scene {
        WindowGroup {
            RootView().environment(AlarmCenter.shared)
        }
        .modelContainer(for: [Alarm.self, StreakEntry.self, SavedVerse.self, VerseHighlight.self, VerseNote.self])
    }
}
