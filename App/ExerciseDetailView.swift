import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise
    @State private var activePlan: WorkoutPlan?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                demo
                meta
                technique
                Color.clear.frame(height: 90)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(Palette.bg)
        .safeAreaInset(edge: .bottom) { practiceBar }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.surface, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .fullScreenCover(item: $activePlan) { plan in ActiveWorkoutView(plan: plan) }
    }

    private var demo: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous)
                    .fill(Palette.surface)
                    .overlay(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous)
                        .stroke(Palette.border, lineWidth: 1))
                // faint grid backdrop reinforcing the "line" motif
                GeometryReader { geo in
                    Path { p in
                        let step: CGFloat = 26
                        var x: CGFloat = 0
                        while x < geo.size.width { p.move(to: .init(x: x, y: 0)); p.addLine(to: .init(x: x, y: geo.size.height)); x += step }
                        var y: CGFloat = 0
                        while y < geo.size.height { p.move(to: .init(x: 0, y: y)); p.addLine(to: .init(x: geo.size.width, y: y)); y += step }
                    }
                    .stroke(Palette.border.opacity(0.5), lineWidth: 0.5)
                }
                .clipShape(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous))

                TechniqueFigureView(motion: exercise.motion)
                    .padding(20)

                Text("LIVE FORM")
                    .font(.mono(9, .semibold)).tracking(1.5)
                    .foregroundStyle(Palette.bg)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Palette.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .padding(14)
            }
            .frame(height: 260)
        }
    }

    private var meta: some View {
        HStack(spacing: 12) {
            metaChip(icon: "target", title: exercise.group.title, label: "Muscle")
            metaChip(icon: "dumbbell", title: exercise.equipment, label: "Setup")
            metaChip(icon: "flame", title: "\(Int(exercise.kcalPerMin))/min", label: "Burn")
        }
    }

    private func metaChip(icon: String, title: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.system(size: 14)).foregroundStyle(Palette.accentDim)
            Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(label.uppercased()).font(.mono(9, .medium)).tracking(0.8).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 14)
    }

    private var technique: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: exercise.cue, title: "How to perform it")
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(exercise.steps.enumerated()), id: \.offset) { idx, step in
                    HStack(alignment: .top, spacing: 14) {
                        Text("\(idx + 1)")
                            .font(.mono(13, .bold)).foregroundStyle(Palette.accent)
                            .frame(width: 24, height: 24)
                            .background(Palette.accentDeep)
                            .clipShape(Circle())
                        Text(step)
                            .font(.system(size: 15))
                            .foregroundStyle(Palette.text)
                            .lineSpacing(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 12)
                    if idx < exercise.steps.count - 1 {
                        Rectangle().fill(Palette.border).frame(height: 1).padding(.leading, 38)
                    }
                }
            }
            .card(padding: 16)
        }
    }

    private var practiceBar: some View {
        Button {
            activePlan = WorkoutPlan.from(exercise: exercise)
        } label: {
            HStack { Image(systemName: "timer"); Text("Practice · 4 × 40s") }
        }
        .buttonStyle(AccentButtonStyle())
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 10)
        .background(Palette.surface.overlay(Rectangle().fill(Palette.border).frame(height: 1), alignment: .top)
            .ignoresSafeArea(edges: .bottom))
    }
}
