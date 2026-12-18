import SwiftData
import SwiftUI

/// Edits a copy, so Cancel really cancels.
struct AlarmEditor: View {
    let alarm: Alarm?
    @Environment(AlarmCenter.self) private var center
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Alarm
    @State private var confirmDelete = false

    init(alarm: Alarm?) {
        self.alarm = alarm
        let draft = Alarm()
        if let alarm { draft.copySettings(from: alarm) }
        _draft = State(initialValue: draft)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section { AlarmTimePicker(alarm: draft).frame(maxWidth: .infinity) }
                    Section {
                        DayPicker(days: $draft.repeatDays)
                    } header: { Text("Repeat") } footer: {
                        if draft.repeatDays.isEmpty { Text("No days chosen, so it rings once.") }
                    }
                    Section {
                        NavigationLink { SoundPicker(selected: $draft.toneIdentifier) } label: {
                            LabeledContent("Sound", value: AlarmTone.find(id: draft.toneIdentifier).displayName)
                        }
                        Picker("Questions", selection: $draft.questionCount) { ForEach(1...3, id: \.self) { Text("\($0)") } }
                        Picker("Snooze", selection: $draft.maxSnoozes) {
                            Text("Off").tag(0)
                            Text("Once").tag(1)
                            Text("Twice").tag(2)
                            Text("3 times").tag(3)
                        }
                        TextField("Name (optional)", text: $draft.label)
                    }
                    if alarm != nil {
                        Button("Delete alarm", role: .destructive) { confirmDelete = true }
                            .confirmationDialog("Delete this alarm?", isPresented: $confirmDelete, titleVisibility: .visible) {
                                Button("Delete alarm", role: .destructive, action: delete)
                            }
                    }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(alarm == nil ? "New alarm" : "Edit alarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save) }
            }
        }
        .onDisappear { TonePreviewPlayer.shared.stop() }
    }

    private func save() {
        let target = alarm ?? draft
        if let alarm { alarm.copySettings(from: draft) } else { context.insert(draft) }
        target.isEnabled = true
        Task { await center.save(target) }
        dismiss()
    }

    private func delete() {
        if let alarm {
            center.remove(alarm)
            context.delete(alarm)
        }
        dismiss()
    }
}

extension Alarm {
    func copySettings(from other: Alarm) {
        label = other.label
        hour24 = other.hour24
        minute = other.minute
        repeatDays = other.repeatDays
        questionCount = other.questions
        maxSnoozes = other.maxSnoozes
        toneIdentifier = other.toneIdentifier
    }
}

struct AlarmTimePicker: View {
    @Bindable var alarm: Alarm

    var body: some View {
        DatePicker("Time", selection: Binding(
            get: { Calendar.current.date(bySettingHour: alarm.hour24, minute: alarm.minute, second: 0, of: Date()) ?? Date() },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                alarm.hour24 = parts.hour ?? 6
                alarm.minute = parts.minute ?? 0
            }
        ), displayedComponents: .hourAndMinute)
        .datePickerStyle(.wheel)
        .labelsHidden()
    }
}

struct DayPicker: View {
    @Binding var days: [Int]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<7) { day in
                let on = days.contains(day)
                Button {
                    if on { days.removeAll { $0 == day } } else { days = (days + [day]).sorted() }
                } label: {
                    Text(Calendar.current.veryShortWeekdaySymbols[day])
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(on ? Theme.navy : Color.primary)
                        .background(on ? Theme.gold : Color.secondary.opacity(0.15), in: .rect(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Calendar.current.weekdaySymbols[day])
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

struct SoundPicker: View {
    @Binding var selected: String

    var body: some View {
        List(AlarmTone.all) { tone in
            Button {
                selected = tone.id
                TonePreviewPlayer.shared.preview(tone)
            } label: {
                HStack {
                    Text(tone.displayName)
                    Spacer()
                    if selected == tone.id { Image(systemName: "checkmark").foregroundStyle(Theme.accent) }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected == tone.id ? .isSelected : [])
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Sound")
        .onDisappear { TonePreviewPlayer.shared.stop() }
    }
}
