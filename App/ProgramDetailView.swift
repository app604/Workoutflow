import SwiftUI

struct ProgramDetailView: View {
    let program: Program
    @State private var activePlan: WorkoutPlan?

    private var exercises: [Exercise] { ExerciseLibrary.byIDs(program.exerciseIDs) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                hero
                intervals
                exerciseList
                Color.clear.frame(height: 90)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(Palette.bg)
        .safeAreaInset(edge: .bottom) { startBar }
        .navigationTitle(program.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.surface, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .fullScreenCover(item: $activePlan) { plan in
            ActiveWorkoutView(plan: plan)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack { Tag(text: program.goal.title); Tag(text: program.level.title); Spacer() }
            Text(program.summary)
                .font(.system(size: 17))
                .foregroundStyle(Palette.text)
                .lineSpacing(3)
            HStack(spacing: 12) {
                statBox(value: "\(program.estimatedSeconds / 60)", unit: "min", label: "Duration")
                statBox(value: "\(program.rounds)", unit: "x", label: "Rounds")
                statBox(value: "~\(program.estimatedCalories)", unit: "kcal", label: "Burn")
            }
        }
    }

    private func statBox(value: String, unit: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            (Text(value).font(.mono(20, .bold)).foregroundStyle(Palette.text)
             + Text(" \(unit)").font(.mono(11)).foregroundStyle(Palette.textMuted))
            Text(label.uppercased()).font(.mono(9, .medium)).tracking(0.8).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 12, fill: Palette.surface)
    }

    private var intervals: some View {
        HStack(spacing: 0) {
            intervalCol(value: "\(program.workSeconds)s", label: "Work", color: Palette.accent)
            Rectangle().fill(Palette.border).frame(width: 1, height: 36)
            intervalCol(value: "\(program.restSeconds)s", label: "Rest", color: Palette.textMuted)
            Rectangle().fill(Palette.border).frame(width: 1, height: 36)
            intervalCol(value: "\(program.exerciseIDs.count)", label: "Moves", color: Palette.text)
        }
        .card(padding: 16)
    }

    private func intervalCol(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.mono(18, .bold)).foregroundStyle(color)
            Text(label.uppercased()).font(.mono(9.5, .medium)).tracking(1).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity)
    }

    private var exerciseList: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "The circuit", title: "Exercises")
            ForEach(Array(exercises.enumerated()), id: \.offset) { idx, ex in
                NavigationLink(value: ex) {
                    HStack(spacing: 14) {
                        Text(String(format: "%02d", idx + 1))
                            .font(.mono(13, .bold)).foregroundStyle(Palette.accentDim)
                            .frame(width: 26, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ex.name).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                            Text("\(ex.group.title) · \(ex.equipment)")
                                .font(.mono(11)).foregroundStyle(Palette.textMuted)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Palette.textFaint)
                    }
                    .card(padding: 14)
                }
                .buttonStyle(.plain)
            }
        }
        .navigationDestination(for: Exercise.self) { ex in ExerciseDetailView(exercise: ex) }
    }

    private var startBar: some View {
        Button {
            activePlan = WorkoutPlan.from(program: program)
        } label: {
            HStack { Image(systemName: "play.fill"); Text("Start Workout") }
        }
        .buttonStyle(AccentButtonStyle())
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(Palette.surface.overlay(Rectangle().fill(Palette.border).frame(height: 1), alignment: .top)
            .ignoresSafeArea(edges: .bottom))
    }
}
