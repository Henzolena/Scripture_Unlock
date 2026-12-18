import SwiftData
import SwiftUI

struct AlarmsView: View {
    @Environment(AlarmCenter.self) private var center
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Alarm.createdAt)]) private var alarms: [Alarm]
    @State private var editing: Alarm?
    @State private var adding = false
    @State private var testing = false

    var body: some View {
        List {
            if alarms.contains(where: \.isEnabled), center.isAllowed != true || center.problem != nil {
                AlarmProblemRow().listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            }
            Section {
                ForEach(alarms) { alarm in row(alarm) }
                    .onDelete { indexes in
                        for alarm in indexes.map({ alarms[$0] }) {
                            center.remove(alarm)
                            context.delete(alarm)
                        }
                    }
            }
            if !alarms.isEmpty {
                Section {
                    Button(testing ? "Ringing in 10 seconds. Lock your phone to try it." : "Test the sound") {
                        Task {
                            testing = await center.ringTest(soundFile: AlarmTone.find(id: alarms[0].toneIdentifier).filename + ".caf")
                            try? await Task.sleep(for: .seconds(12))
                            testing = false
                        }
                    }
                    .disabled(testing)
                    .listRowBackground(Theme.card)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .readableList()
        .background(Theme.background)
        .overlay {
            if alarms.isEmpty {
                ContentUnavailableView {
                    Label("No alarms", systemImage: "alarm")
                } description: {
                    Text("Add one to wake up to Scripture.")
                } actions: {
                    Button("Add alarm") { adding = true }.buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle("Alarms")
        .toolbar { Button("Add alarm", systemImage: "plus") { adding = true } }
        .sheet(isPresented: $adding) { AlarmEditor(alarm: nil).largerTextOnIPad() }
        .sheet(item: $editing) { AlarmEditor(alarm: $0).largerTextOnIPad() }
    }

    private func row(_ alarm: Alarm) -> some View {
        HStack {
            Button { editing = alarm } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(alarm.clockText).font(.largeTitle.weight(.light))
                    Text([alarm.label, alarm.daysText].filter { !$0.isEmpty }.joined(separator: ", "))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens this alarm to change it")
            Toggle("On", isOn: Binding(get: { alarm.isEnabled }, set: { on in
                alarm.isEnabled = on
                Task { await center.save(alarm) }
            }))
            .labelsHidden()
            .accessibilityLabel("\(alarm.clockText) alarm")
        }
        .opacity(alarm.isEnabled ? 1 : 0.55)
        .listRowBackground(Theme.card)
    }
}

extension Alarm {
    var clockText: String {
        let date = Calendar.current.date(bySettingHour: hour24, minute: minute, second: 0, of: Date()) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}
