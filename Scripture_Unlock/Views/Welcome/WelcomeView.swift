import SwiftData
import SwiftUI

/// Three short steps: what it does, when to wake up, and permission to ring.
struct WelcomeView: View {
    let onDone: () -> Void
    @Environment(AlarmCenter.self) private var center
    @Environment(\.modelContext) private var context
    @State private var step: Int
    @State private var alarm = Alarm()

    init(step: Int = 0, onDone: @escaping () -> Void) {
        _step = State(initialValue: step)
        self.onDone = onDone
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 0)
            switch step {
            case 0: intro
            case 1: time
            default: permission
            }
            Spacer(minLength: 0)
            buttons
        }
        .padding(24)
        .frame(maxWidth: 680)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [Theme.navy, Theme.night], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .animation(.default, value: step)
    }

    private var intro: some View {
        VStack(spacing: 18) {
            Image(systemName: "sun.horizon.fill").font(.system(size: 64)).foregroundStyle(Theme.gold)
                .accessibilityHidden(true)
            Text("Wake up to Scripture").font(.largeTitle.bold()).fontDesign(.serif)
            Text("Your alarm rings. You read a few verses, answer a question, and start the day.")
                .font(.title3).foregroundStyle(.white.opacity(0.8))
        }
        .multilineTextAlignment(.center)
    }

    private var time: some View {
        VStack(spacing: 18) {
            Text("When do you wake up?").font(.title.bold()).fontDesign(.serif).multilineTextAlignment(.center)
            AlarmTimePicker(alarm: alarm)
            DayPicker(days: $alarm.repeatDays)
        }
    }

    private var permission: some View {
        VStack(spacing: 18) {
            Image(systemName: "alarm.fill").font(.system(size: 56)).foregroundStyle(Theme.gold).accessibilityHidden(true)
            Text("Let it ring").font(.title.bold()).fontDesign(.serif)
            Text("You'll be asked if this app can set alarms. Say yes, or your alarm can't ring.")
                .font(.title3).foregroundStyle(.white.opacity(0.8))
            Text("It rings even in silent mode.").font(.subheadline).foregroundStyle(Theme.gold)
        }
        .multilineTextAlignment(.center)
    }

    private var buttons: some View {
        VStack(spacing: 14) {
            MainButton(title: ["Get started", "Next", "Set my alarm"][step], dark: true) {
                if step < 2 { step += 1 } else { finish(withAlarm: true) }
            }
            Button(step == 0 ? "Skip" : "Not now") { finish(withAlarm: false) }
                .foregroundStyle(.white.opacity(0.75))
                .frame(minHeight: 44)
        }
    }

    private func finish(withAlarm: Bool) {
        guard withAlarm else { return onDone() }
        Task {
            // Ask first, so the question appears here and not over the main screen.
            await center.requestAccess()
            context.insert(alarm)
            await center.save(alarm)
            onDone()
        }
    }
}
