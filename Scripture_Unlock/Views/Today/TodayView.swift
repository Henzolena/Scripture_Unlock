import SwiftData
import SwiftUI

/// The home screen: today's reading, the next alarm, and this week.
struct TodayView: View {
    @Environment(AlarmCenter.self) private var center
    @Query private var alarms: [Alarm]
    @Query private var entries: [StreakEntry]
    @AppStorage(ReadingPlan.storageKey) private var plan = ReadingPlan.standard
    @State private var reading: Reading?

    private var readDays: [Date] { entries.filter { $0.dismissedAt != nil }.map(\.date) }
    private var isReadToday: Bool { readDays.contains { Calendar.current.isDateInToday($0) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let today = plan.today() { readingCard(today) }
                    AlarmProblemRow()
                    alarmRow
                    week
                }
                .padding(20)
                .page()
            }
            .background(Theme.background)
            .screenTitle("Today")
        }
        .fullScreenCover(item: $reading) { today in
            ReadingFlow(reading: today, questionCount: 2) { reading = nil }.largerTextOnIPad()
        }
    }

    private func readingCard(_ today: Reading) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(isReadToday ? "Done today" : "Today's reading", systemImage: isReadToday ? "checkmark.circle.fill" : "book.fill")
                .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.gold)
            Text(today.title).font(.title.bold()).fontDesign(.serif)
            Text(plan == .favourites ? today.detail : "\(plan.name) · \(today.detail)").foregroundStyle(.white.opacity(0.8))
            MainButton(title: isReadToday ? "Read again" : "Read now", dark: true) { reading = today }
                .padding(.top, 10)
        }
        .foregroundStyle(.white)
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Theme.navy, Theme.night], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: .rect(cornerRadius: 24))
    }

    private var alarmRow: some View {
        let next = alarms.compactMap { alarm in alarm.nextRing().map { (alarm, $0) } }.min { $0.1 < $1.1 }
        return NavigationLink { AlarmsView() } label: {
            HStack(spacing: 14) {
                Image(systemName: "alarm").font(.title2).foregroundStyle(Theme.accent).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Next alarm").font(.subheadline).foregroundStyle(.secondary)
                    Text(next.map { $0.1.alarmText } ?? "None set").font(.headline)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.tertiary).accessibilityHidden(true)
            }
            .card()
        }
        .buttonStyle(.plain)
    }

    private var weekTitle: some View { Text("This week").font(.headline) }

    @ViewBuilder
    private func streakText(_ streak: Int) -> some View {
        if streak > 0 { Text(streak == 1 ? "1 day" : "\(streak) days in a row").foregroundStyle(Theme.goldText) }
    }

    private var week: some View {
        let streak = Streak.count(readDays: readDays)
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return VStack(alignment: .leading, spacing: 14) {
            ViewThatFits(in: .horizontal) {
                HStack { weekTitle; Spacer(); streakText(streak) }
                VStack(alignment: .leading) { weekTitle; streakText(streak) }
            }
            HStack {
                ForEach(0..<7) { offset in
                    let day = calendar.date(byAdding: .day, value: offset, to: start) ?? start
                    let read = readDays.contains { calendar.isDate($0, inSameDayAs: day) }
                    VStack(spacing: 6) {
                        Text(day, format: .dateTime.weekday(.narrow)).font(.caption).foregroundStyle(.secondary)
                        Image(systemName: read ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(read ? Theme.goldText : calendar.isDateInToday(day) ? Theme.accent : Color.secondary.opacity(0.35))
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(read ? "read" : "not read")")
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)     // seven columns must fit across the screen
        }
        .card()
    }
}

/// Says plainly when alarms can't ring, and offers the fix.
struct AlarmProblemRow: View {
    @Environment(AlarmCenter.self) private var center
    @Environment(\.openURL) private var openURL
    @Query private var alarms: [Alarm]

    var body: some View {
        if let text {
            VStack(alignment: .leading, spacing: 10) {
                Label(text, systemImage: "exclamationmark.triangle.fill").font(.subheadline)
                if center.isAllowed != true {
                    Button("Let alarms ring") {
                        if center.isAllowed == nil {
                            Task {
                                await center.requestAccess()
                                for alarm in alarms { await center.save(alarm) }
                            }
                        } else if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }
                    .font(.subheadline.bold())
                    .frame(minHeight: 44)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.18), in: .rect(cornerRadius: 16))
        }
    }

    private var text: String? {
        guard alarms.contains(where: \.isEnabled) else { return nil }
        return center.isAllowed == true ? center.problem : "Your alarms can't ring yet. This app needs permission to set alarms."
    }
}

extension Date {
    /// "Today, 6:00 AM", "Tomorrow, 6:00 AM" or "Friday, 6:00 AM"
    var alarmText: String {
        let time = formatted(date: .omitted, time: .shortened)
        if Calendar.current.isDateInToday(self) { return "Today, \(time)" }
        if Calendar.current.isDateInTomorrow(self) { return "Tomorrow, \(time)" }
        return "\(formatted(.dateTime.weekday(.wide))), \(time)"
    }
}
