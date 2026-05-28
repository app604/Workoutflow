import SwiftUI
import SwiftData

struct WorkoutBuilderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selected: [String] = []
    @State private var workSeconds = 40
    @State private var restSeconds = 20
    @State private var filter: MuscleGroup? = nil

    private let workOptions = [20, 30, 40, 45, 60]
    private let restOptions = [10, 15, 20, 30]

    private var exercises: [Exercise] {
        guard let filter else { return ExerciseLibrary.all }
        return ExerciseLibrary.group(filter)
    }
    private var canSave: Bool { !selected.isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                nameField
                intervalPickers
                pickExercises
                Color.clear.frame(height: 90)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(Palette.bg)
        .navigationTitle("New Workout")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.surface, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom) { saveBar }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Workout name").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
            TextField("e.g. Morning Burner", text: $name)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Palette.text)
                .padding(.horizontal, 16).frame(height: 52)
                .background(Palette.surface)
                .clipShape(RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous)
                    .stroke(Palette.border, lineWidth: 1))
        }
    }

    private var intervalPickers: some View {
        VStack(alignment: .leading, spacing: 14) {
            intervalRow(title: "Work seconds", options: workOptions, selection: $workSeconds, suffix: "s")
            intervalRow(title: "Rest seconds", options: restOptions, selection: $restSeconds, suffix: "s")
        }
    }

    private func intervalRow(title: String, options: [Int], selection: Binding<Int>, suffix: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { v in
                    FilterChip(title: "\(v)\(suffix)", selected: selection.wrappedValue == v) {
                        selection.wrappedValue = v
                    }
                }
            }
        }
    }

    private var pickExercises: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Add exercises").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
                Spacer()
                Text("\(selected.count) selected").font(.mono(11, .medium)).foregroundStyle(Palette.accentDim)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", selected: filter == nil) { filter = nil }
                    ForEach(MuscleGroup.allCases) { g in
                        FilterChip(title: g.title, selected: filter == g) { filter = (filter == g) ? nil : g }
                    }
                }
            }
            VStack(spacing: 10) {
                ForEach(exercises) { ex in
                    let isSel = selected.contains(ex.id)
                    Button {
                        if isSel { selected.removeAll { $0 == ex.id } } else { selected.append(ex.id) }
                    } label: {
                        HStack(spacing: 14) {
                            GroupGlyph(group: ex.group, size: 20)
                                .frame(width: 40, height: 40)
                                .background(Palette.surface2).clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ex.name).font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.text)
                                Text(ex.group.title).font(.mono(10)).foregroundStyle(Palette.textMuted)
                            }
                            Spacer()
                            ZStack {
                                RoundedRectangle(cornerRadius: 7).stroke(isSel ? Palette.accent : Palette.border, lineWidth: 2)
                                    .frame(width: 24, height: 24)
                                if isSel {
                                    RoundedRectangle(cornerRadius: 7).fill(Palette.accent).frame(width: 24, height: 24)
                                    Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.bg)
                                }
                            }
                        }
                        .card(padding: 12, fill: isSel ? Palette.accentDeep : Palette.surface)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var saveBar: some View {
        Button(action: save) {
            Text(canSave ? "Save Workout · \(selected.count) moves" : "Select at least one exercise")
        }
        .buttonStyle(AccentButtonStyle(enabled: canSave))
        .disabled(!canSave)
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 10)
        .background(Palette.surface.overlay(Rectangle().fill(Palette.border).frame(height: 1), alignment: .top)
            .ignoresSafeArea(edges: .bottom))
    }

    private func save() {
        guard canSave else { return }
        let finalName = name.trimmingCharacters(in: .whitespaces).isEmpty ? "My Workout" : name.trimmingCharacters(in: .whitespaces)
        let workout = CustomWorkout(name: finalName, exerciseIDs: selected,
                                    workSeconds: workSeconds, restSeconds: restSeconds)
        modelContext.insert(workout)
        dismiss()
    }
}
