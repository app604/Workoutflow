import SwiftUI
import SwiftData

// MARK: - A runnable workout assembled for the timer engine

struct WorkoutPlan: Identifiable {
    let id = UUID()
    let title: String
    let kind: String
    let steps: [Exercise]   // already expanded across rounds
    let workSeconds: Int
    let restSeconds: Int

    static func from(program: Program) -> WorkoutPlan {
        var steps: [Exercise] = []
        for _ in 0..<program.rounds {
            steps.append(contentsOf: ExerciseLibrary.byIDs(program.exerciseIDs))
        }
        return WorkoutPlan(title: program.name, kind: "Program", steps: steps,
                           workSeconds: program.workSeconds, restSeconds: program.restSeconds)
    }

    static func from(custom: CustomWorkout) -> WorkoutPlan {
        WorkoutPlan(title: custom.name, kind: "Custom",
                    steps: ExerciseLibrary.byIDs(custom.exerciseIDs),
                    workSeconds: custom.workSeconds, restSeconds: custom.restSeconds)
    }

    static func from(exercise: Exercise) -> WorkoutPlan {
        WorkoutPlan(title: exercise.name, kind: "Exercise",
                    steps: Array(repeating: exercise, count: 4),
                    workSeconds: 40, restSeconds: 20)
    }
}

// MARK: - Root

struct ContentView: View {
    var body: some View {
        LaunchGate { RootNative() }
    }
}

enum AppTab: Int, CaseIterable {
    case train, exercises, progress, settings
    var title: String {
        switch self {
        case .train: return "Train"
        case .exercises: return "Exercises"
        case .progress: return "Progress"
        case .settings: return "Settings"
        }
    }
    var icon: String {
        switch self {
        case .train: return "bolt.heart"
        case .exercises: return "list.bullet.rectangle"
        case .progress: return "chart.bar.xaxis"
        case .settings: return "gearshape"
        }
    }
}

struct RootNative: View {
    @Query private var profiles: [UserProfile]
    @State private var selected: AppTab = .train

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            if profile?.onboardingDone == true {
                mainShell
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: profile?.onboardingDone)
    }

    private var mainShell: some View {
        VStack(spacing: 0) {
            ZStack {
                switch selected {
                case .train: TrainView(startTab: $selected)
                case .exercises: ExercisesView()
                case .progress: StatsView()
                case .settings: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BottomBar(selected: $selected)
        }
    }
}

struct BottomBar: View {
    @Binding var selected: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isOn = selected == tab
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selected = tab }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20, weight: isOn ? .semibold : .regular))
                            .symbolVariant(isOn ? .fill : .none)
                        Text(tab.title)
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(isOn ? Palette.accent : Palette.textFaint)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 4)
        .frame(height: 62)
        .background(
            Palette.surface
                .overlay(Rectangle().fill(Palette.border).frame(height: 1), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
