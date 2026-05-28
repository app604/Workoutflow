import SwiftUI
import SwiftData
import UIKit
import UserNotifications

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var sessions: [WorkoutSession]
    @Query private var measurements: [BodyMeasurement]
    @Query private var customWorkouts: [CustomWorkout]

    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @State private var brightness: Double = Double(UIScreen.main.brightness)
    @State private var showReset = false

    private let privacyURL = URL(string: "https://app.websitepolicies.com/policies/view/tvheniak")!

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    identity
                    group(title: "Preferences") {
                        brightnessCard
                        notificationsCard
                    }
                    group(title: "Legal") {
                        row(icon: "lock.shield", title: "Privacy Policy", trailing: "Open") {
                            UIApplication.shared.open(privacyURL)
                        }
                    }
                    group(title: "About") { aboutCard }
                    group(title: "Data") {
                        row(icon: "trash", title: "Reset all data", trailing: nil, destructive: true) {
                            showReset = true
                        }
                    }
                    Color.clear.frame(height: 12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(Palette.bg)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Palette.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .confirmationDialog("Reset all data?", isPresented: $showReset, titleVisibility: .visible) {
                Button("Erase everything", role: .destructive) { resetAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently removes your profile, history, measurements and custom workouts.")
            }
        }
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("LINE").font(.mono(13, .bold)).tracking(7).foregroundStyle(Palette.accent)
            Text("Workout Flow").font(.system(size: 26, weight: .bold)).foregroundStyle(Palette.text)
        }
        .padding(.top, 6)
    }

    // MARK: preferences

    private var brightnessCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(systemName: "sun.max").font(.system(size: 17)).foregroundStyle(Palette.accentDim).frame(width: 24)
                Text("Brightness").font(.system(size: 16, weight: .medium)).foregroundStyle(Palette.text)
                Spacer()
                Text("\(Int((brightness * 100).rounded()))%").font(.mono(12, .semibold)).foregroundStyle(Palette.textMuted)
            }
            HStack(spacing: 12) {
                Image(systemName: "sun.min").font(.system(size: 13)).foregroundStyle(Palette.textFaint)
                Slider(value: Binding(
                    get: { brightness },
                    set: { newValue in
                        brightness = newValue
                        UIScreen.main.brightness = CGFloat(newValue)
                    }
                ), in: 0...1)
                .tint(Palette.accent)
                Image(systemName: "sun.max.fill").font(.system(size: 15)).foregroundStyle(Palette.textFaint)
            }
        }
        .card(padding: 16)
    }

    private var notificationsCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "bell.badge").font(.system(size: 17)).foregroundStyle(Palette.accentDim).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text("Notifications").font(.system(size: 16, weight: .medium)).foregroundStyle(Palette.text)
                Text("Workout reminders & streak alerts").font(.mono(10)).foregroundStyle(Palette.textFaint)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { notificationsEnabled },
                set: { newValue in
                    notificationsEnabled = newValue
                    if newValue { requestNotificationAccess() }
                }
            ))
            .labelsHidden()
            .tint(Palette.accent)
        }
        .card(padding: 16)
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Line Workout Flow is a training companion for home and gym sessions. Programs, a full exercise library with live form demos, interval timers, progress tracking and streaks — all on your device.")
                .font(.system(size: 14)).foregroundStyle(Palette.textMuted).lineSpacing(3)
            HStack {
                Text("Version").font(.mono(12)).foregroundStyle(Palette.textFaint)
                Spacer()
                Text("1.0.0").font(.mono(12, .semibold)).foregroundStyle(Palette.textMuted)
            }
            .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous).stroke(Palette.border, lineWidth: 1))
    }

    private func group<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased()).font(.mono(10, .semibold)).tracking(1.4).foregroundStyle(Palette.textFaint)
            content()
        }
    }

    private func row(icon: String, title: String, trailing: String?, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.system(size: 17))
                    .foregroundStyle(destructive ? Palette.danger : Palette.accentDim)
                    .frame(width: 24)
                Text(title).font(.system(size: 16, weight: .medium))
                    .foregroundStyle(destructive ? Palette.danger : Palette.text)
                Spacer()
                if let trailing {
                    Text(trailing).font(.mono(12, .medium)).foregroundStyle(Palette.textMuted)
                }
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.textFaint)
            }
            .card(padding: 16)
        }
        .buttonStyle(.plain)
    }

    private func requestNotificationAccess() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if !granted {
                DispatchQueue.main.async { notificationsEnabled = false }
            }
        }
    }

    private func resetAll() {
        sessions.forEach { modelContext.delete($0) }
        measurements.forEach { modelContext.delete($0) }
        customWorkouts.forEach { modelContext.delete($0) }
        profiles.forEach { modelContext.delete($0) }
    }
}
