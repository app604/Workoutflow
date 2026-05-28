import SwiftUI
import SwiftData

struct TrainView: View {
    @Binding var startTab: AppTab
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @Query(sort: \CustomWorkout.createdAt, order: .reverse) private var customWorkouts: [CustomWorkout]

    @State private var activePlan: WorkoutPlan?

    private var profile: UserProfile? { profiles.first }
    private var streak: Int { Stats.currentStreak(sessions) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    StreakStrip(sessions: sessions)
                    todayStats
                    recommended
                    customSection
                    programsSection
                    Color.clear.frame(height: 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(Palette.bg)
            .navigationDestination(for: Program.self) { program in
                ProgramDetailView(program: program)
            }
            .navigationDestination(for: String.self) { route in
                if route == "builder" { WorkoutBuilderView() }
            }
            .fullScreenCover(item: $activePlan) { plan in ActiveWorkoutView(plan: plan) }
        }
    }

    // MARK: custom workouts

    private var customSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionHeader(eyebrow: "Your routines", title: "Custom Workouts")
                Spacer()
                NavigationLink(value: "builder") {
                    Image(systemName: "plus").font(.system(size: 15, weight: .bold)).foregroundStyle(Palette.bg)
                        .frame(width: 36, height: 36).background(Palette.accent).clipShape(Circle())
                }
            }
            if customWorkouts.isEmpty {
                NavigationLink(value: "builder") {
                    EmptyState(systemIcon: "square.stack.3d.up",
                               title: "Build your own",
                               message: "Pick moves from the library and assemble a workout that fits your space and time. Tap to start.")
                        .card(padding: 8)
                }
                .buttonStyle(.plain)
            } else {
                ForEach(customWorkouts) { w in
                    CustomWorkoutRow(workout: w) {
                        activePlan = WorkoutPlan.from(custom: w)
                    }
                    .contextMenu {
                        Button(role: .destructive) { modelContext.delete(w) } label: { Label("Delete", systemImage: "trash") }
                    }
                }
            }
        }
    }

    // MARK: header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting).eyebrow()
                Text(profile?.goal.title ?? "Train Today")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Palette.text)
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "flame.fill").font(.system(size: 13))
                Text("\(streak)").font(.mono(15, .bold))
            }
            .foregroundStyle(streak > 0 ? Palette.accent : Palette.textFaint)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(Palette.surface)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Palette.border, lineWidth: 1))
        }
        .padding(.top, 6)
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    // MARK: today stats

    private var todayStats: some View {
        let today = sessions.filter { Calendar.current.isDateInToday($0.date) }
        let mins = today.reduce(0) { $0 + $1.durationMinutes }
        let cals = today.reduce(0) { $0 + $1.calories }
        return HStack(spacing: 12) {
            miniStat(value: "\(today.count)", label: "Workouts")
            miniStat(value: "\(mins)", label: "Minutes")
            miniStat(value: "\(cals)", label: "Calories")
        }
    }

    private func miniStat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.mono(22, .bold)).foregroundStyle(Palette.text)
            Text(label.uppercased()).font(.mono(9.5, .medium)).tracking(0.8)
                .foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 14)
    }

    // MARK: recommended

    @ViewBuilder private var recommended: some View {
        let program = Stats.recommended(for: profile, sessions: sessions)
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "For your goal", title: "Recommended")
            NavigationLink(value: program) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Tag(text: program.level.title)
                        Tag(text: "\(program.estimatedSeconds / 60) min")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.accent)
                    }
                    Text(program.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Palette.text)
                    Text(program.summary)
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.textMuted)
                        .lineSpacing(2)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 18) {
                        metaItem(icon: "repeat", text: "\(program.rounds) rounds")
                        metaItem(icon: "square.stack.3d.up", text: "\(program.exerciseIDs.count) moves")
                        metaItem(icon: "flame", text: "~\(program.estimatedCalories) kcal")
                    }
                    .padding(.top, 2)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    LinearGradient(colors: [Palette.accentDeep, Palette.surface],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous)
                    .stroke(Palette.borderStrong, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private func metaItem(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11))
            Text(text).font(.mono(11, .medium))
        }
        .foregroundStyle(Palette.textMuted)
    }

    // MARK: programs

    private var programsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "All programs", title: "Browse by goal")
            ForEach(Goal.allCases) { goal in
                VStack(alignment: .leading, spacing: 10) {
                    Text(goal.title.uppercased())
                        .font(.mono(11, .semibold)).tracking(1.2)
                        .foregroundStyle(Palette.accentDim)
                    ForEach(ProgramLibrary.forGoal(goal)) { program in
                        NavigationLink(value: program) { ProgramRow(program: program) }
                            .buttonStyle(.plain)
                    }
                }
            }
            Button {
                startTab = .exercises
            } label: {
                HStack {
                    Image(systemName: "square.grid.2x2")
                    Text("Explore the exercise library")
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                }
            }
            .buttonStyle(GhostButtonStyle())
            .padding(.top, 4)
        }
    }
}

struct ProgramRow: View {
    let program: Program
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Palette.surface2)
                    .frame(width: 48, height: 48)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Palette.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(program.name).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                Text("\(program.level.title) · \(program.estimatedSeconds / 60) min · \(program.exerciseIDs.count) moves")
                    .font(.mono(11, .medium)).foregroundStyle(Palette.textMuted)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.textFaint)
        }
        .card(padding: 12)
    }
}

// MARK: - Custom workout row

struct CustomWorkoutRow: View {
    let workout: CustomWorkout
    var onStart: () -> Void
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.surface2).frame(width: 46, height: 46)
                Image(systemName: "square.stack.3d.up.fill").font(.system(size: 18)).foregroundStyle(Palette.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(workout.name).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text).lineLimit(1)
                Text("\(workout.exerciseIDs.count) moves · \(workout.workSeconds)s / \(workout.restSeconds)s")
                    .font(.mono(11)).foregroundStyle(Palette.textMuted)
            }
            Spacer()
            Button(action: onStart) {
                Image(systemName: "play.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.bg)
                    .frame(width: 38, height: 38).background(Palette.accent).clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .card(padding: 12)
    }
}

// MARK: - Streak strip (Habitline-style line of days)

struct StreakStrip: View {
    let sessions: [WorkoutSession]
    private var cal: Calendar { Calendar.current }

    var body: some View {
        let days = (0..<7).reversed().map { cal.date(byAdding: .day, value: -$0, to: cal.startOfDay(for: Date()))! }
        let trained = Set(sessions.map { cal.startOfDay(for: $0.date) })
        let df: DateFormatter = { let f = DateFormatter(); f.dateFormat = "EEEEE"; return f }()

        return HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let active = trained.contains(day)
                let isToday = cal.isDateInToday(day)
                VStack(spacing: 8) {
                    Text(df.string(from: day))
                        .font(.mono(10, .medium))
                        .foregroundStyle(isToday ? Palette.accent : Palette.textFaint)
                    ZStack {
                        Circle()
                            .fill(active ? Palette.accent : Palette.surface2)
                            .frame(width: 30, height: 30)
                        Circle()
                            .stroke(isToday ? Palette.accent : Palette.border, lineWidth: isToday ? 1.5 : 1)
                            .frame(width: 30, height: 30)
                        if active {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Palette.bg)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .card(padding: 14)
    }
}
