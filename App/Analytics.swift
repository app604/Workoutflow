import Foundation

// MARK: - Derived stats computed from persisted sessions / measurements

enum StatsRange: String, CaseIterable, Identifiable {
    case week, month, all
    var id: String { rawValue }
    var title: String {
        switch self {
        case .week: return "Week"
        case .month: return "Month"
        case .all: return "All"
        }
    }
}

struct DailyBucket: Identifiable {
    let id = UUID()
    let label: String
    let date: Date
    var minutes: Int
    var calories: Int
}

enum Stats {
    private static var cal: Calendar { Calendar.current }

    /// Consecutive-day streak ending today or yesterday.
    static func currentStreak(_ sessions: [WorkoutSession]) -> Int {
        let days = Set(sessions.map { cal.startOfDay(for: $0.date) })
        guard !days.isEmpty else { return 0 }
        var streak = 0
        var cursor = cal.startOfDay(for: Date())
        // Allow the streak to still be "alive" if the last workout was yesterday.
        if !days.contains(cursor) {
            cursor = cal.date(byAdding: .day, value: -1, to: cursor)!
            if !days.contains(cursor) { return 0 }
        }
        while days.contains(cursor) {
            streak += 1
            cursor = cal.date(byAdding: .day, value: -1, to: cursor)!
        }
        return streak
    }

    static func longestStreak(_ sessions: [WorkoutSession]) -> Int {
        let days = Set(sessions.map { cal.startOfDay(for: $0.date) }).sorted()
        guard !days.isEmpty else { return 0 }
        var best = 1, run = 1
        for i in 1..<days.count {
            if cal.date(byAdding: .day, value: 1, to: days[i - 1]) == days[i] {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
        }
        return best
    }

    static func totalCalories(_ s: [WorkoutSession]) -> Int { s.reduce(0) { $0 + $1.calories } }
    static func totalMinutes(_ s: [WorkoutSession]) -> Int { s.reduce(0) { $0 + $1.durationMinutes } }

    static func inRange(_ sessions: [WorkoutSession], _ range: StatsRange) -> [WorkoutSession] {
        switch range {
        case .all: return sessions
        case .week:
            let from = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date()))!
            return sessions.filter { $0.date >= from }
        case .month:
            let from = cal.date(byAdding: .day, value: -29, to: cal.startOfDay(for: Date()))!
            return sessions.filter { $0.date >= from }
        }
    }

    /// Buckets for the chart. Week = 7 days, Month = 4 week-blocks, All = up to 6 month-blocks.
    static func buckets(_ sessions: [WorkoutSession], _ range: StatsRange) -> [DailyBucket] {
        let df = DateFormatter()
        switch range {
        case .week:
            df.dateFormat = "EEEEE"
            return (0..<7).reversed().map { offset in
                let day = cal.date(byAdding: .day, value: -offset, to: cal.startOfDay(for: Date()))!
                let inDay = sessions.filter { cal.isDate($0.date, inSameDayAs: day) }
                return DailyBucket(label: df.string(from: day), date: day,
                                   minutes: inDay.reduce(0) { $0 + $1.durationMinutes },
                                   calories: inDay.reduce(0) { $0 + $1.calories })
            }
        case .month:
            return (0..<4).reversed().map { wOffset in
                let end = cal.date(byAdding: .day, value: -7 * wOffset, to: cal.startOfDay(for: Date()))!
                let start = cal.date(byAdding: .day, value: -6, to: end)!
                let inWeek = sessions.filter { $0.date >= start && $0.date <= cal.date(byAdding: .day, value: 1, to: end)! }
                return DailyBucket(label: "W\(4 - wOffset)", date: start,
                                   minutes: inWeek.reduce(0) { $0 + $1.durationMinutes },
                                   calories: inWeek.reduce(0) { $0 + $1.calories })
            }
        case .all:
            df.dateFormat = "MMM"
            return (0..<6).reversed().map { mOffset in
                let month = cal.date(byAdding: .month, value: -mOffset, to: Date())!
                let comps = cal.dateComponents([.year, .month], from: month)
                let inMonth = sessions.filter {
                    let c = cal.dateComponents([.year, .month], from: $0.date)
                    return c.year == comps.year && c.month == comps.month
                }
                return DailyBucket(label: df.string(from: month), date: month,
                                   minutes: inMonth.reduce(0) { $0 + $1.durationMinutes },
                                   calories: inMonth.reduce(0) { $0 + $1.calories })
            }
        }
    }

    static func isUnlocked(_ a: Achievement, sessions: [WorkoutSession], measurements: [BodyMeasurement]) -> Bool {
        progress(a, sessions: sessions, measurements: measurements) >= 1
    }

    /// 0...1 progress toward an achievement.
    static func progress(_ a: Achievement, sessions: [WorkoutSession], measurements: [BodyMeasurement]) -> Double {
        let value: Double
        let target: Double
        switch a.kind {
        case .sessions(let n): value = Double(sessions.count); target = Double(n)
        case .streak(let n): value = Double(currentStreak(sessions)); target = Double(n)
        case .totalCalories(let n): value = Double(totalCalories(sessions)); target = Double(n)
        case .totalMinutes(let n): value = Double(totalMinutes(sessions)); target = Double(n)
        case .singleSessionMinutes(let n):
            value = Double(sessions.map { $0.durationMinutes }.max() ?? 0); target = Double(n)
        case .measurementsLogged(let n): value = Double(measurements.count); target = Double(n)
        }
        guard target > 0 else { return 0 }
        return min(1, value / target)
    }

    /// Picks a program suited to the profile, nudging the level up after enough sessions.
    static func recommended(for profile: UserProfile?, sessions: [WorkoutSession]) -> Program {
        guard let profile else { return ProgramLibrary.all[0] }
        let pool = ProgramLibrary.forGoal(profile.goal)
        let effectiveLevel: FitnessLevel = sessions.count >= 12
            ? .advanced
            : (sessions.count >= 5 ? .intermediate : profile.level)
        return pool.first { $0.level == effectiveLevel }
            ?? pool.first { $0.level == profile.level }
            ?? pool.first
            ?? ProgramLibrary.all[0]
    }
}
