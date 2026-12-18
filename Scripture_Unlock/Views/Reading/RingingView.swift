import SwiftData
import SwiftUI

/// Shown when the alarm has rung and the reading is still to do.
struct RingingView: View {
    let alarm: Alarm
    @Environment(AlarmCenter.self) private var center
    @State private var sound: AlarmSound
    @State private var isReading = false
    @State private var askToStop = false
    /// Fixed when the alarm rings, so the wake screen and the reading always agree.
    @State private var reading = TodayReading.current()
    @ScaledMetric(relativeTo: .largeTitle) private var clockSize = 76.0

    init(alarm: Alarm) {
        self.alarm = alarm
        _sound = State(initialValue: AlarmSound(tone: .find(id: alarm.toneIdentifier)))
    }

    var body: some View {
        Group {
            if isReading, let reading {
                ReadingFlow(reading: reading, questionCount: alarm.questions, isAlarm: true, onTouch: sound.touched) {
                    sound.finish()
                    center.finishRing()
                }
            } else {
                wakeUp
            }
        }
        .onAppear { sound.start() }
        .onDisappear { sound.finish() }
    }

    private var wakeUp: some View {
        VStack(spacing: 16) {
            Spacer()
            TimelineView(.everyMinute) { timeline in
                Text(timeline.date, format: .dateTime.hour().minute())
                    .font(.system(size: clockSize, weight: .light)).minimumScaleFactor(0.5).lineLimit(1)
            }
            Text(Calendar.current.component(.hour, from: Date()) < 12 ? "Good morning" : "Time to read")
                .font(.title).fontDesign(.serif)
            if let reading {
                Text("\(reading.title)\n\(reading.detail)")
                    .multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.75))
            }
            Spacer()
            MainButton(title: "Start reading", dark: true) {
                sound.touched()
                isReading = true
            }
            Button("I can't read today") { askToStop = true }
                .foregroundStyle(.white.opacity(0.7)).frame(minHeight: 44)
                .confirmationDialog("Stop the alarm without reading?", isPresented: $askToStop, titleVisibility: .visible) {
                    Button("Stop the alarm", role: .destructive) {
                        sound.finish()
                        center.finishRing()
                    }
                    Button("Keep going", role: .cancel) {}
                }
        }
        .padding(24)
        .frame(maxWidth: 680)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [Theme.navy, Theme.night], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }
}
