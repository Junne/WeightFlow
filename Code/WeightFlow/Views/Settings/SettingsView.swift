import SwiftUI
import SwiftData

/// Settings / Reminders page — three grouped sections (Reminder / Goal / Motivation)
/// plus a live notification preview that reflects current settings.
struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: SettingsViewModel(
            profileRepository: UserProfileRepository(context: modelContext)
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let profile = viewModel.profile {
                        reminderSection(profile: profile)
                        goalSection(profile: profile)
                        motivationSection(profile: profile)
                        NotificationPreviewCard(
                            timeLabel: viewModel.notificationPreviewTimeLabel,
                            title: viewModel.notificationPreviewTitle,
                            bodyText: viewModel.notificationPreviewBody
                        )
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.wfBackground.ignoresSafeArea())
            .navigationTitle("Reminders")
            .navigationBarTitleDisplayMode(.large)
        }
        .task {
            await viewModel.refreshAuthStatus()
        }
        // Editor sheets
        .sheet(isPresented: $viewModel.showingTimePicker) {
            if let profile = viewModel.profile {
                TimePickerSheet(
                    time: profile.reminderTime ?? defaultTime,
                    onConfirm: { newTime in
                        Task { await viewModel.setReminderTime(newTime) }
                        viewModel.showingTimePicker = false
                    },
                    onCancel: { viewModel.showingTimePicker = false }
                )
                .presentationDetents([.medium])
            }
        }
        .sheet(isPresented: $viewModel.showingRepeatPicker) {
            if let profile = viewModel.profile {
                RepeatPickerSheet(
                    selectedDays: profile.reminderDays,
                    onConfirm: { days in
                        Task { await viewModel.setReminderDays(days) }
                        viewModel.showingRepeatPicker = false
                    },
                    onCancel: { viewModel.showingRepeatPicker = false }
                )
                .presentationDetents([.medium])
            }
        }
        .sheet(isPresented: $viewModel.showingSoundPicker) {
            if let profile = viewModel.profile {
                SoundPickerSheet(
                    selected: profile.reminderSound,
                    onConfirm: { sound in
                        Task { await viewModel.setReminderSound(sound) }
                        viewModel.showingSoundPicker = false
                    },
                    onCancel: { viewModel.showingSoundPicker = false }
                )
                .presentationDetents([.medium])
            }
        }
        .sheet(isPresented: $viewModel.showingTargetWeight) {
            if let profile = viewModel.profile {
                WeightPickerSheet(
                    title: "Target Weight",
                    value: profile.targetWeight ?? 70.0,
                    onConfirm: { kg in
                        viewModel.setTargetWeight(kg)
                        viewModel.showingTargetWeight = false
                    },
                    onCancel: { viewModel.showingTargetWeight = false }
                )
                .presentationDetents([.medium])
            }
        }
        .sheet(isPresented: $viewModel.showingStartingWeight) {
            if let profile = viewModel.profile {
                WeightPickerSheet(
                    title: "Starting Weight",
                    value: profile.startingWeight ?? 75.0,
                    onConfirm: { kg in
                        viewModel.setStartingWeight(kg)
                        viewModel.showingStartingWeight = false
                    },
                    onCancel: { viewModel.showingStartingWeight = false }
                )
                .presentationDetents([.medium])
            }
        }
        .sheet(isPresented: $viewModel.showingWeeklyLoss) {
            if let profile = viewModel.profile {
                WeightPickerSheet(
                    title: "Weekly Loss Goal",
                    value: profile.weeklyLossGoal ?? 0.5,
                    onConfirm: { kg in
                        viewModel.setWeeklyLossGoal(kg)
                        viewModel.showingWeeklyLoss = false
                    },
                    onCancel: { viewModel.showingWeeklyLoss = false }
                )
                .presentationDetents([.medium])
            }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private func reminderSection(profile: UserProfile) -> some View {
        Text("REMINDER")
            .sectionCaption()
        SettingsGroup {
            SettingsToggleRow(
                icon: "bell.fill",
                iconColor: Color(red: 1.00, green: 0.27, blue: 0.23),
                label: "Daily Weight Reminder",
                isOn: Binding(
                    get: { profile.reminderEnabled },
                    set: { newValue in
                        Task { await viewModel.setReminderEnabled(newValue) }
                    }
                ),
                showDivider: true
            )
            SettingsValueRow(
                icon: "clock.fill",
                iconColor: Color(red: 1.00, green: 0.58, blue: 0.00),
                label: "Reminder Time",
                value: timeLabel(profile.reminderTime),
                action: { viewModel.showingTimePicker = true },
                showDivider: true
            )
            SettingsFrequencyRow(
                icon: "calendar",
                iconColor: Color(red: 1.00, green: 0.80, blue: 0.00),
                label: "Repeat",
                selectedDays: profile.reminderDays,
                action: { viewModel.showingRepeatPicker = true },
                showDivider: true
            )
            SettingsValueRow(
                icon: "speaker.wave.2.fill",
                iconColor: Color(red: 0.34, green: 0.34, blue: 0.86),
                label: "Sound",
                value: profile.reminderSound.label,
                action: { viewModel.showingSoundPicker = true },
                showDivider: false
            )
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func goalSection(profile: UserProfile) -> some View {
        Text("GOAL SETTINGS")
            .sectionCaption()
        SettingsGroup {
            SettingsValueRow(
                icon: "target",
                iconColor: Color.wfGreen,
                label: "Target Weight",
                value: weightLabel(profile.targetWeight, default: 70.0),
                action: { viewModel.showingTargetWeight = true },
                showDivider: true
            )
            SettingsValueRow(
                icon: "waveform.path.ecg",
                iconColor: Color.wfBlue,
                label: "Starting Weight",
                value: weightLabel(profile.startingWeight, default: 75.0),
                action: { viewModel.showingStartingWeight = true },
                showDivider: true
            )
            SettingsValueRow(
                icon: "chart.bar.fill",
                iconColor: Color(red: 1.00, green: 0.27, blue: 0.45),
                label: "Weekly Loss Goal",
                value: weightLabel(profile.weeklyLossGoal, default: 0.5),
                action: { viewModel.showingWeeklyLoss = true },
                showDivider: false
            )
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func motivationSection(profile: UserProfile) -> some View {
        Text("MOTIVATION")
            .sectionCaption()
        SettingsGroup {
            SettingsToggleRow(
                icon: "hand.thumbsup.fill",
                iconColor: Color(red: 1.00, green: 0.58, blue: 0.00),
                label: "Motivational Quotes",
                isOn: Binding(
                    get: { profile.motivationalQuotesEnabled },
                    set: { viewModel.setMotivationalQuotesEnabled($0) }
                ),
                showDivider: true
            )
            SettingsToggleRow(
                icon: "star.fill",
                iconColor: Color(red: 1.00, green: 0.80, blue: 0.00),
                label: "Celebrate Streaks",
                isOn: Binding(
                    get: { profile.celebrateStreaksEnabled },
                    set: { viewModel.setCelebrateStreaksEnabled($0) }
                ),
                showDivider: true
            )
            SettingsToggleRow(
                icon: "heart.fill",
                iconColor: Color.wfGreen,
                label: "Weekly Progress Email",
                isOn: Binding(
                    get: { profile.weeklyEmailEnabled },
                    set: { viewModel.setWeeklyEmailEnabled($0) }
                ),
                showDivider: false
            )
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Helpers

    private var defaultTime: Date {
        Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: .now) ?? .now
    }

    private func timeLabel(_ date: Date?) -> String {
        guard let date else { return "20:00" }
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private func weightLabel(_ value: Double?, default defaultValue: Double) -> String {
        let display = value ?? defaultValue
        return String(format: "%.1f kg", display)
    }
}

// MARK: - Editor sheets

private struct TimePickerSheet: View {
    let time: Date
    let onConfirm: (Date) -> Void
    let onCancel: () -> Void

    @State private var picked: Date

    init(time: Date, onConfirm: @escaping (Date) -> Void, onCancel: @escaping () -> Void) {
        self.time = time
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        self._picked = State(initialValue: time)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel", action: onCancel)
                    .foregroundStyle(Color.wfInk3)
                Spacer()
                Text("Reminder Time")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { onConfirm(picked) }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.wfBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            DatePicker("", selection: $picked, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding(.horizontal, 8)
        }
        .background(Color.wfBackground)
    }
}

private struct RepeatPickerSheet: View {
    let selectedDays: Set<Weekday>
    let onConfirm: (Set<Weekday>) -> Void
    let onCancel: () -> Void

    @State private var picked: Set<Weekday>

    init(selectedDays: Set<Weekday>, onConfirm: @escaping (Set<Weekday>) -> Void, onCancel: @escaping () -> Void) {
        self.selectedDays = selectedDays
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        self._picked = State(initialValue: selectedDays)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel", action: onCancel)
                    .foregroundStyle(Color.wfInk3)
                Spacer()
                Text("Repeat")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { onConfirm(picked) }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.wfBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            HStack(spacing: 8) {
                ForEach(Weekday.allCases) { day in
                    dayButton(for: day)
                }
            }
            .padding(.vertical, 32)

            Spacer()
        }
        .background(Color.wfBackground)
    }

    private func dayButton(for day: Weekday) -> some View {
        Button {
            if picked.contains(day) {
                picked.remove(day)
            } else {
                picked.insert(day)
            }
        } label: {
            Text(day.shortLabel)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(picked.contains(day) ? Color.white : Color.wfInk)
                .frame(width: 44, height: 44)
                .background(picked.contains(day) ? Color.wfGreen : Color.wfBackground)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

private struct SoundPickerSheet: View {
    let selected: ReminderSound
    let onConfirm: (ReminderSound) -> Void
    let onCancel: () -> Void

    @State private var picked: ReminderSound

    init(selected: ReminderSound, onConfirm: @escaping (ReminderSound) -> Void, onCancel: @escaping () -> Void) {
        self.selected = selected
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        self._picked = State(initialValue: selected)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel", action: onCancel)
                    .foregroundStyle(Color.wfInk3)
                Spacer()
                Text("Sound")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { onConfirm(picked) }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.wfBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            VStack(spacing: 0) {
                ForEach(ReminderSound.allCases, id: \.self) { sound in
                    soundRow(sound)
                }
            }
            .padding(.horizontal, 16)

            Spacer()
        }
        .background(Color.wfBackground)
    }

    private func soundRow(_ sound: ReminderSound) -> some View {
        Button {
            picked = sound
        } label: {
            HStack {
                Text(sound.label)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.wfInk)
                Spacer()
                if picked == sound {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.wfBlue)
                }
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.wfLine).frame(height: 0.5)
        }
    }
}

private struct WeightPickerSheet: View {
    let title: String
    let value: Double
    let onConfirm: (Double) -> Void
    let onCancel: () -> Void

    @State private var picked: Double

    init(title: String, value: Double, onConfirm: @escaping (Double) -> Void, onCancel: @escaping () -> Void) {
        self.title = title
        self.value = value
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        self._picked = State(initialValue: value)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel", action: onCancel)
                    .foregroundStyle(Color.wfInk3)
                Spacer()
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { onConfirm(picked) }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.wfBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            VStack(spacing: 8) {
                Text(String(format: "%.1f", picked))
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .monospacedDigit()
                Text("kg")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                Slider(value: $picked, in: 0...200, step: 0.1)
                    .tint(Color.wfGreen)
                    .padding(.horizontal, 16)
            }
            .padding(.top, 32)

            Spacer()
        }
        .background(Color.wfBackground)
    }
}

// MARK: - Section caption style

private extension Text {
    func sectionCaption() -> some View {
        self.font(.system(size: 13, weight: .regular))
            .foregroundStyle(Color.wfInk3)
            .tracking(0.04 * 13)
            .padding(.horizontal, 16)
            .padding(.top, 22)
            .padding(.bottom, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    SettingsView(modelContext: WeightFlowPreview.context)
}