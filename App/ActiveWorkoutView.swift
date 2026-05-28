import SwiftUI
import SwiftData
import UIKit

struct ActiveWorkoutView: View {
    let plan: WorkoutPlan

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private enum Phase { case getReady, work, rest, finished }

    @State private var phase: Phase = .getReady
    @State private var stepIndex = 0
    @State private var secondsLeft = 3
    @State private var phaseTotal = 3
    @State private var paused = false
    @State private var totalElapsed = 0
    @State private var caloriesFloat: Double = 0
    @State private var showQuit = false
    @State private var saved = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var current: Exercise? { plan.steps.indices.contains(stepIndex) ? plan.steps[stepIndex] : nil }
    private var nextExercise: Exercise? { plan.steps.indices.contains(stepIndex + 1) ? plan.steps[stepIndex + 1] : nil }
    private var overallProgress: Double {
        guard !plan.steps.isEmpty else { return 0 }
        return min(1, (Double(stepIndex) + (phase == .finished ? 1 : 0.5)) / Double(plan.steps.count))
    }

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            if phase == .finished {
                summary
            } else {
                running
            }
        }
        .onReceive(timer) { _ in tick() }
    }

    // MARK: running

    private var running: some View {
        VStack(spacing: 0) {
            topBar
            Spacer()
            phaseLabel
            ring
            exerciseInfo
            Spacer()
            controls
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 28)
    }

    private var topBar: some View {
        VStack(spacing: 14) {
            HStack {
                Button { showQuit = true } label: {
                    Image(systemName: "xmark").font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Palette.textMuted)
                        .frame(width: 40, height: 40)
                        .background(Palette.surface).clipShape(Circle())
                }
                Spacer()
                Text(plan.title.uppercased())
                    .font(.mono(11, .semibold)).tracking(1.4).foregroundStyle(Palette.textMuted)
                Spacer()
                Text("\(min(stepIndex + 1, plan.steps.count))/\(plan.steps.count)")
                    .font(.mono(13, .bold)).foregroundStyle(Palette.accent)
                    .frame(width: 40)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.surface3).frame(height: 4)
                    Capsule().fill(Palette.accent)
                        .frame(width: geo.size.width * overallProgress, height: 4)
                        .animation(.easeInOut, value: overallProgress)
                }
            }.frame(height: 4)
        }
        .padding(.top, 12)
        .confirmationDialog("End this workout?", isPresented: $showQuit, titleVisibility: .visible) {
            Button("Discard workout", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        }
    }

    private var phaseLabel: some View {
        Text(phaseTitle.uppercased())
            .font(.mono(14, .semibold)).tracking(3)
            .foregroundStyle(phase == .rest ? Palette.textMuted : Palette.accent)
            .padding(.bottom, 18)
    }

    private var phaseTitle: String {
        switch phase {
        case .getReady: return "Get Ready"
        case .work: return "Work"
        case .rest: return "Rest"
        case .finished: return ""
        }
    }

    private var ring: some View {
        RingProgress(progress: phaseFraction,
                     color: phase == .rest ? Palette.textMuted : Palette.accent,
                     lineWidth: 14) {
            VStack(spacing: 2) {
                Text("\(secondsLeft)")
                    .font(.mono(64, .bold)).foregroundStyle(Palette.text)
                    .contentTransition(.numericText())
                Text("seconds").font(.mono(11)).foregroundStyle(Palette.textFaint)
            }
        }
        .frame(width: 240, height: 240)
    }

    private var phaseFraction: Double {
        guard phaseTotal > 0 else { return 0 }
        return Double(phaseTotal - secondsLeft) / Double(phaseTotal)
    }

    @ViewBuilder private var exerciseInfo: some View {
        VStack(spacing: 14) {
            if phase == .rest, let next = nextExercise {
                TechniqueFigureView(motion: next.motion, animate: !paused).frame(height: 96)
                Text("Up next").font(.mono(10, .medium)).tracking(1).foregroundStyle(Palette.textFaint)
                Text(next.name).font(.system(size: 22, weight: .bold)).foregroundStyle(Palette.text)
            } else if let current {
                TechniqueFigureView(motion: current.motion, animate: !paused && phase == .work).frame(height: 96)
                Text(current.name).font(.system(size: 24, weight: .bold)).foregroundStyle(Palette.text)
                Text(current.cue).font(.system(size: 14)).foregroundStyle(Palette.textMuted)
            }
        }
        .padding(.top, 26)
        .frame(height: 210)
    }

    private var controls: some View {
        HStack(spacing: 14) {
            Button { paused.toggle() } label: {
                Image(systemName: paused ? "play.fill" : "pause.fill")
                    .font(.system(size: 22, weight: .bold)).foregroundStyle(Palette.bg)
                    .frame(width: 72, height: 72).background(Palette.accent).clipShape(Circle())
            }
            Button { skipPhase() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 20)).foregroundStyle(Palette.text)
                    .frame(width: 60, height: 60).background(Palette.surface2).clipShape(Circle())
                    .overlay(Circle().stroke(Palette.border, lineWidth: 1))
            }
        }
    }

    // MARK: engine

    private func tick() {
        guard !paused, phase != .finished else { return }
        if phase == .work, let current { caloriesFloat += current.kcalPerMin / 60.0 }
        totalElapsed += 1
        secondsLeft -= 1
        if secondsLeft <= 0 { advancePhase() }
    }

    private func advancePhase() {
        haptic()
        switch phase {
        case .getReady:
            enterWork(index: 0)
        case .work:
            if stepIndex >= plan.steps.count - 1 {
                phase = .finished
            } else if plan.restSeconds > 0 {
                phase = .rest; phaseTotal = plan.restSeconds; secondsLeft = plan.restSeconds
            } else {
                enterWork(index: stepIndex + 1)
            }
        case .rest:
            enterWork(index: stepIndex + 1)
        case .finished:
            break
        }
    }

    private func enterWork(index: Int) {
        stepIndex = index
        phase = .work
        phaseTotal = plan.workSeconds
        secondsLeft = plan.workSeconds
    }

    private func skipPhase() {
        secondsLeft = 0
        advancePhase()
    }

    private func haptic() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.impactOccurred()
    }

    // MARK: summary

    private var summary: some View {
        let calories = Int(caloriesFloat.rounded())
        let distinct = Set(plan.steps.map { $0.id }).count
        return VStack(spacing: 0) {
            Spacer()
            ZStack {
                Circle().fill(Palette.accentDeep).frame(width: 110, height: 110)
                Image(systemName: "checkmark")
                    .font(.system(size: 44, weight: .bold)).foregroundStyle(Palette.accent)
            }
            Text("Workout Complete")
                .font(.system(size: 28, weight: .bold)).foregroundStyle(Palette.text)
                .padding(.top, 22)
            Text(plan.title).font(.system(size: 15)).foregroundStyle(Palette.textMuted).padding(.top, 4)

            HStack(spacing: 12) {
                summaryStat(value: timeString(totalElapsed), label: "Time")
                summaryStat(value: "\(calories)", label: "Kcal")
                summaryStat(value: "\(distinct)", label: "Moves")
            }
            .padding(.top, 30)
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 10) {
                Button {
                    save(calories: calories, distinct: distinct)
                } label: { Text(saved ? "Saved" : "Save & Finish") }
                .buttonStyle(AccentButtonStyle(enabled: !saved))
                .disabled(saved)

                Button("Discard") { dismiss() }
                    .buttonStyle(GhostButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
    }

    private func summaryStat(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value).font(.mono(24, .bold)).foregroundStyle(Palette.text)
            Text(label.uppercased()).font(.mono(10, .medium)).tracking(1).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .card(padding: 0)
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    private func save(calories: Int, distinct: Int) {
        guard !saved else { return }
        let session = WorkoutSession(title: plan.title,
                                     durationSeconds: max(1, totalElapsed),
                                     calories: calories,
                                     exerciseCount: distinct,
                                     kind: plan.kind)
        modelContext.insert(session)
        saved = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { dismiss() }
    }
}
