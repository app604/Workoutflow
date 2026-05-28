import SwiftUI

struct ExercisesView: View {
    @State private var filter: MuscleGroup? = nil

    private var exercises: [Exercise] {
        guard let filter else { return ExerciseLibrary.all }
        return ExerciseLibrary.group(filter)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                filterBar
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(exercises) { ex in
                            NavigationLink(value: ex) { ExerciseRow(exercise: ex) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .padding(.bottom, 16)
                }
            }
            .background(Palette.bg)
            .navigationDestination(for: Exercise.self) { ex in ExerciseDetailView(exercise: ex) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(ExerciseLibrary.all.count) movements").eyebrow()
            Text("Exercise Library")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Palette.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 14)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", selected: filter == nil) { filter = nil }
                ForEach(MuscleGroup.allCases) { g in
                    FilterChip(title: g.title, selected: filter == g) {
                        filter = (filter == g) ? nil : g
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 12)
    }
}

struct ExerciseRow: View {
    let exercise: Exercise
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Palette.surface2)
                    .frame(width: 54, height: 54)
                GroupGlyph(group: exercise.group, size: 24)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(exercise.name).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                Text(exercise.cue).font(.system(size: 13)).foregroundStyle(Palette.textMuted)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(exercise.group.title.uppercased())
                    .font(.mono(9, .semibold)).tracking(0.6).foregroundStyle(Palette.accentDim)
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.textFaint)
            }
        }
        .card(padding: 12)
    }
}
