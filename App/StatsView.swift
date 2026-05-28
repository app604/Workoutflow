import SwiftUI
import SwiftData

struct StatsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @Query(sort: \BodyMeasurement.date, order: .forward) private var measurements: [BodyMeasurement]

    @State private var range: StatsRange = .week
    @State private var showAddMeasurement = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    rangePicker
                    if sessions.isEmpty {
                        EmptyState(systemIcon: "chart.line.uptrend.xyaxis",
                                   title: "No activity yet",
                                   message: "Finish your first workout and your stats, streaks and charts will start filling in here.")
                            .card(padding: 8)
                    } else {
                        totals
                        activityChart
                        streakCard
                    }
                    measurementsSection
                    achievements
                    if !sessions.isEmpty { historySection }
                    Color.clear.frame(height: 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(Palette.bg)
            .sheet(isPresented: $showAddMeasurement) {
                AddMeasurementView().presentationDetents([.medium, .large])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Your numbers").eyebrow()
            Text("Progress").font(.system(size: 28, weight: .bold)).foregroundStyle(Palette.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
    }

    private var rangePicker: some View {
        HStack(spacing: 8) {
            ForEach(StatsRange.allCases) { r in
                FilterChip(title: r.title, selected: range == r) { range = r }
            }
        }
    }

    private var totals: some View {
        let scoped = Stats.inRange(sessions, range)
        return HStack(spacing: 12) {
            StatTile(value: "\(scoped.count)", unit: "", label: "Sessions")
            StatTile(value: "\(Stats.totalMinutes(scoped))", unit: "min", label: "Active")
            StatTile(value: "\(Stats.totalCalories(scoped))", unit: "kcal", label: "Burned")
        }
    }

    private var activityChart: some View {
        let buckets = Stats.buckets(sessions, range)
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Active minutes").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                Spacer()
                Text(range.title.uppercased()).font(.mono(10, .medium)).tracking(1).foregroundStyle(Palette.textFaint)
            }
            ActivityBars(buckets: buckets, metric: { $0.minutes }, unit: "min")
        }
        .card(padding: 18)
    }

    private var streakCard: some View {
        HStack(spacing: 0) {
            streakCol(value: "\(Stats.currentStreak(sessions))", label: "Current Streak", icon: "flame.fill")
            Rectangle().fill(Palette.border).frame(width: 1, height: 44)
            streakCol(value: "\(Stats.longestStreak(sessions))", label: "Longest Streak", icon: "trophy.fill")
        }
        .card(padding: 18)
    }

    private func streakCol(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 13)).foregroundStyle(Palette.accent)
                Text(value).font(.mono(24, .bold)).foregroundStyle(Palette.text)
            }
            Text(label.uppercased()).font(.mono(9.5, .medium)).tracking(1).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity)
    }

    private var measurementsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionHeader(eyebrow: "Body tracking", title: "Measurements")
                Spacer()
                Button { showAddMeasurement = true } label: {
                    Image(systemName: "plus").font(.system(size: 15, weight: .bold)).foregroundStyle(Palette.bg)
                        .frame(width: 36, height: 36).background(Palette.accent).clipShape(Circle())
                }
            }
            if measurements.isEmpty {
                EmptyState(systemIcon: "ruler",
                           title: "Track your body",
                           message: "Log your weight and key measurements to watch the trend over time.",
                           actionTitle: "Add Measurement") { showAddMeasurement = true }
                    .card(padding: 8)
            } else {
                measurementCard
            }
        }
    }

    private var measurementCard: some View {
        let latest = measurements.last!
        let first = measurements.first!
        let delta = latest.weightKg - first.weightKg
        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                (Text(String(format: "%.1f", latest.weightKg)).font(.mono(30, .bold)).foregroundStyle(Palette.text)
                 + Text(" kg").font(.mono(13)).foregroundStyle(Palette.textMuted))
                Spacer()
                if measurements.count > 1 {
                    HStack(spacing: 4) {
                        Image(systemName: delta <= 0 ? "arrow.down.right" : "arrow.up.right").font(.system(size: 11, weight: .bold))
                        Text(String(format: "%+.1f kg", delta)).font(.mono(12, .semibold))
                    }
                    .foregroundStyle(delta <= 0 ? Palette.accent : Palette.danger)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Palette.surface2).clipShape(Capsule())
                }
            }
            if measurements.count > 1 {
                WeightLineChart(points: measurements.map { (date: $0.date, value: $0.weightKg) })
            }
            HStack(spacing: 0) {
                measureCol("Waist", "\(Int(latest.waistCm)) cm")
                Rectangle().fill(Palette.border).frame(width: 1, height: 30)
                measureCol("Chest", "\(Int(latest.chestCm)) cm")
                Rectangle().fill(Palette.border).frame(width: 1, height: 30)
                measureCol("Arm", "\(Int(latest.armCm)) cm")
            }
        }
        .card(padding: 18)
    }

    private func measureCol(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.mono(15, .bold)).foregroundStyle(Palette.text)
            Text(label.uppercased()).font(.mono(9, .medium)).tracking(0.8).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity)
    }

    private var achievements: some View {
        let unlockedCount = AchievementCatalog.all.filter {
            Stats.isUnlocked($0, sessions: sessions, measurements: measurements)
        }.count
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionHeader(eyebrow: "\(unlockedCount)/\(AchievementCatalog.all.count) earned", title: "Achievements")
                Spacer()
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(AchievementCatalog.all) { a in
                    AchievementCard(achievement: a,
                                    unlocked: Stats.isUnlocked(a, sessions: sessions, measurements: measurements),
                                    progress: Stats.progress(a, sessions: sessions, measurements: measurements))
                }
            }
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "\(sessions.count) total", title: "History")
            ForEach(sessions) { session in
                HistoryRow(session: session)
                    .contextMenu {
                        Button(role: .destructive) { modelContext.delete(session) } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    let unlocked: Bool
    let progress: Double
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    Circle().fill(unlocked ? Palette.accentDeep : Palette.surface2).frame(width: 40, height: 40)
                    Image(systemName: unlocked ? "rosette" : "lock.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(unlocked ? Palette.accent : Palette.textFaint)
                }
                Spacer()
                if unlocked {
                    Text("DONE").font(.mono(9, .bold)).tracking(0.8).foregroundStyle(Palette.accent)
                } else {
                    Text("\(Int(progress * 100))%").font(.mono(10, .semibold)).foregroundStyle(Palette.textFaint)
                }
            }
            Text(achievement.title).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(unlocked ? Palette.text : Palette.textMuted)
            Text(achievement.detail).font(.system(size: 12)).foregroundStyle(Palette.textFaint)
                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            if !unlocked {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Palette.surface3).frame(height: 4)
                        Capsule().fill(Palette.accentDim).frame(width: geo.size.width * progress, height: 4)
                    }
                }.frame(height: 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .frame(minHeight: 132, alignment: .topLeading)
        .background(Palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous)
            .stroke(unlocked ? Palette.borderStrong : Palette.border, lineWidth: 1))
    }
}

struct HistoryRow: View {
    let session: WorkoutSession
    private static let df: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "MMM d · HH:mm"; return f
    }()
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.surface2).frame(width: 46, height: 46)
                Image(systemName: "checkmark").font(.system(size: 16, weight: .bold)).foregroundStyle(Palette.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(session.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text).lineLimit(1)
                Text(Self.df.string(from: session.date)).font(.mono(11)).foregroundStyle(Palette.textMuted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(session.durationMinutes) min").font(.mono(13, .bold)).foregroundStyle(Palette.text)
                Text("\(session.calories) kcal").font(.mono(11)).foregroundStyle(Palette.accentDim)
            }
        }
        .card(padding: 12)
    }
}
