import SwiftData
import SwiftUI

/// Decides what is on screen: the welcome, a ringing alarm, or the three tabs.
struct RootView: View {
    @Environment(AlarmCenter.self) private var center
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Alarm.createdAt) private var alarms: [Alarm]
    @AppStorage("welcomeDone") private var welcomeDone = false
    @State private var alarmChanges = 0
    @AppStorage("appearance") private var appearance = "system"

    var body: some View {
        Group {
            if let alarm = center.ringing {
                RingingView(alarm: alarm)
            } else if !welcomeDone && alarms.isEmpty {
                WelcomeView { welcomeDone = true }
            } else {
                MainTabs()
            }
        }
        .tint(Theme.accent)
        .largerTextOnIPad()
        .preferredColorScheme(appearance == "light" ? .light : appearance == "dark" ? .dark : nil)
        .task {
            center.pickUpRing(alarms)       // first, so the check never touches a ringing alarm
            await center.checkAll(alarms, build: Bundle.main.buildNumber)
        }
        .task { for await _ in center.alarmChanges() { alarmChanges += 1 } }
        .onChange(of: alarmChanges) {
            // It rang, or was silenced, while the app was on screen: go straight to the reading.
            if scenePhase == .active { center.pickUpRing(alarms) }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                center.pickUpRing(alarms)
                Task { await center.checkAll(alarms, build: Bundle.main.buildNumber) }
            case .background:
                Task { await center.leftApp() }
            default:
                break
            }
        }
    }
}

struct MainTabs: View {
    var body: some View {
        TabView {
            Tab("Today", systemImage: "sun.max") { TodayView() }
            Tab("Bible", systemImage: "book") { BibleView() }
            Tab("Me", systemImage: "person") { MeView() }
        }
    }
}

extension Bundle {
    var version: String { infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }
    var buildNumber: String { infoDictionary?["CFBundleVersion"] as? String ?? "" }
}
