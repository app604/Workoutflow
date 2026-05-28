import SwiftUI
import SwiftData

struct AddMeasurementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var weight = ""
    @State private var waist = ""
    @State private var chest = ""
    @State private var arm = ""
    @State private var triedSubmit = false

    private var weightValue: Double? {
        let v = Double(weight.replacingOccurrences(of: ",", with: "."))
        return (v ?? 0) > 0 ? v : nil
    }
    private var weightError: Bool { triedSubmit && weightValue == nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Log today's numbers. Only weight is required — the rest are optional and help track shape over time.")
                        .font(.system(size: 14)).foregroundStyle(Palette.textMuted).lineSpacing(2)
                        .padding(.top, 4)

                    field(label: "Weight", unit: "kg", text: $weight, required: true, error: weightError,
                          errorText: "Enter a weight greater than 0")
                    field(label: "Waist", unit: "cm", text: $waist)
                    field(label: "Chest", unit: "cm", text: $chest)
                    field(label: "Arm", unit: "cm", text: $arm)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Palette.bg)
            .navigationTitle("New Measurement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundStyle(Palette.textMuted)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: save) { Text("Save Measurement") }
                    .buttonStyle(AccentButtonStyle())
                    .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 12)
                    .background(Palette.surface.overlay(Rectangle().fill(Palette.border).frame(height: 1), alignment: .top))
            }
        }
        .presentationBackground(Palette.bg)
    }

    private func field(label: String, unit: String, text: Binding<String>,
                       required: Bool = false, error: Bool = false, errorText: String = "") -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(label).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
                if required { Text("Required").font(.mono(9, .medium)).foregroundStyle(Palette.accentDim) }
                else { Text("Optional").font(.mono(9, .medium)).foregroundStyle(Palette.textFaint) }
            }
            HStack {
                TextField("0", text: text)
                    .keyboardType(.decimalPad)
                    .font(.mono(18, .semibold))
                    .foregroundStyle(Palette.text)
                Text(unit).font(.mono(13)).foregroundStyle(Palette.textFaint)
            }
            .padding(.horizontal, 16).frame(height: 52)
            .background(Palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous)
                .stroke(error ? Palette.danger : Palette.border, lineWidth: 1))
            if error {
                Text(errorText).font(.system(size: 12)).foregroundStyle(Palette.danger)
            }
        }
    }

    private func save() {
        triedSubmit = true
        guard let w = weightValue else { return }
        func num(_ s: String) -> Double { Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0 }
        let m = BodyMeasurement(weightKg: w, waistCm: num(waist), chestCm: num(chest), armCm: num(arm))
        modelContext.insert(m)
        dismiss()
    }
}
