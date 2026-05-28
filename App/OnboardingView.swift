import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var step = 0
    @State private var level: FitnessLevel? = nil
    @State private var goal: Goal? = nil

    private let totalSteps = 3

    var body: some View {
        VStack(spacing: 0) {
            progressLine
                .padding(.horizontal, 20)
                .padding(.top, 16)

            TabView(selection: $step) {
                welcome.tag(0)
                levelStep.tag(1)
                goalStep.tag(2)
            }
            .tabViewStyle(.page(indexDisplayStyle: .never))
            .animation(.easeInOut, value: step)

            footer
                .padding(.horizontal, 20)
                .padding(.bottom, 18)
        }
        .background(Palette.bg.ignoresSafeArea())
    }

    // MARK: progress

    private var progressLine: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.surface3).frame(height: 4)
                Capsule().fill(Palette.accent)
                    .frame(width: geo.size.width * CGFloat(step + 1) / CGFloat(totalSteps), height: 4)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: step)
            }
        }
        .frame(height: 4)
    }

    // MARK: steps

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
            Text("LINE")
                .font(.mono(15, .bold)).tracking(8).foregroundStyle(Palette.accent)
            Text("Workout\nFlow")
                .font(.system(size: 46, weight: .bold))
                .foregroundStyle(Palette.text)
                .lineSpacing(2)
                .padding(.top, 8)
            Text("Train at home or in the gym with guided programs, a full exercise library and progress that actually adds up.")
                .font(.system(size: 16))
                .foregroundStyle(Palette.textMuted)
                .lineSpacing(3)
                .padding(.top, 16)
                .frame(maxWidth: 320, alignment: .leading)

            // line-figure flourish
            TechniqueFigureView(motion: .jack)
                .frame(height: 180)
                .padding(.top, 24)

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
    }

    private var levelStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            stepHeader(eyebrow: "Step 1 of 3", title: "What's your level?",
                       subtitle: "We'll match the right intensity from day one.")
            VStack(spacing: 12) {
                ForEach(FitnessLevel.allCases) { item in
                    selectableCard(title: item.title, blurb: item.blurb, selected: level == item) {
                        level = item
                    }
                }
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            stepHeader(eyebrow: "Step 2 of 3", title: "Pick your goal",
                       subtitle: "Your recommended programs adapt to this.")
            VStack(spacing: 12) {
                ForEach(Goal.allCases) { item in
                    selectableCard(title: item.title, blurb: item.blurb, selected: goal == item) {
                        goal = item
                    }
                }
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }

    private func stepHeader(eyebrow: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eyebrow).eyebrow()
            Text(title).font(.system(size: 30, weight: .bold)).foregroundStyle(Palette.text)
            Text(subtitle).font(.system(size: 15)).foregroundStyle(Palette.textMuted)
        }
    }

    private func selectableCard(title: String, blurb: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                    Text(blurb).font(.system(size: 13)).foregroundStyle(Palette.textMuted)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                ZStack {
                    Circle().stroke(selected ? Palette.accent : Palette.border, lineWidth: 2)
                        .frame(width: 24, height: 24)
                    if selected { Circle().fill(Palette.accent).frame(width: 13, height: 13) }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(selected ? Palette.accentDeep : Palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous)
                    .stroke(selected ? Palette.accent : Palette.border, lineWidth: selected ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: footer

    private var footer: some View {
        Button(action: advance) {
            Text(step == totalSteps - 1 ? "Start Training" : "Continue")
        }
        .buttonStyle(AccentButtonStyle(enabled: canAdvance))
        .disabled(!canAdvance)
    }

    private var canAdvance: Bool {
        switch step {
        case 1: return level != nil
        case 2: return goal != nil
        default: return true
        }
    }

    private func advance() {
        if step < totalSteps - 1 {
            withAnimation { step += 1 }
        } else {
            finish()
        }
    }

    private func finish() {
        guard let level, let goal else { return }
        let profile = UserProfile(level: level, goal: goal)
        modelContext.insert(profile)
    }
}
