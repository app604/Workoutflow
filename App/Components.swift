import SwiftUI

// MARK: - Animated line-figure technique demo (the app's signature motif)

/// A 13-joint stick figure built from two keyframe poses, interpolated on a loop.
struct Pose {
    var head, neck, shoulderL, shoulderR, elbowL, elbowR, handL, handR: CGPoint
    var pelvis, kneeL, kneeR, footL, footR: CGPoint
    var headR: CGFloat

    static func lerp(_ a: Pose, _ b: Pose, _ t: CGFloat) -> Pose {
        func p(_ x: CGPoint, _ y: CGPoint) -> CGPoint {
            CGPoint(x: x.x + (y.x - x.x) * t, y: x.y + (y.y - x.y) * t)
        }
        return Pose(head: p(a.head, b.head), neck: p(a.neck, b.neck),
                    shoulderL: p(a.shoulderL, b.shoulderL), shoulderR: p(a.shoulderR, b.shoulderR),
                    elbowL: p(a.elbowL, b.elbowL), elbowR: p(a.elbowR, b.elbowR),
                    handL: p(a.handL, b.handL), handR: p(a.handR, b.handR),
                    pelvis: p(a.pelvis, b.pelvis), kneeL: p(a.kneeL, b.kneeL), kneeR: p(a.kneeR, b.kneeR),
                    footL: p(a.footL, b.footL), footR: p(a.footR, b.footR),
                    headR: a.headR + (b.headR - a.headR) * t)
    }
}

enum PoseLibrary {
    static func keyframes(_ m: MotionType) -> (Pose, Pose) {
        switch m {
        case .squat:
            let a = Pose(head: .init(x:0.5,y:0.15), neck: .init(x:0.5,y:0.25),
                         shoulderL:.init(x:0.39,y:0.28), shoulderR:.init(x:0.61,y:0.28),
                         elbowL:.init(x:0.34,y:0.42), elbowR:.init(x:0.66,y:0.42),
                         handL:.init(x:0.33,y:0.56), handR:.init(x:0.67,y:0.56),
                         pelvis:.init(x:0.5,y:0.55), kneeL:.init(x:0.44,y:0.73), kneeR:.init(x:0.56,y:0.73),
                         footL:.init(x:0.43,y:0.92), footR:.init(x:0.57,y:0.92), headR:0.075)
            let b = Pose(head:.init(x:0.5,y:0.27), neck:.init(x:0.5,y:0.37),
                         shoulderL:.init(x:0.39,y:0.40), shoulderR:.init(x:0.61,y:0.40),
                         elbowL:.init(x:0.34,y:0.40), elbowR:.init(x:0.66,y:0.40),
                         handL:.init(x:0.40,y:0.34), handR:.init(x:0.60,y:0.34),
                         pelvis:.init(x:0.5,y:0.64), kneeL:.init(x:0.37,y:0.74), kneeR:.init(x:0.63,y:0.74),
                         footL:.init(x:0.42,y:0.92), footR:.init(x:0.58,y:0.92), headR:0.075)
            return (a, b)
        case .jack:
            let a = Pose(head:.init(x:0.5,y:0.15), neck:.init(x:0.5,y:0.25),
                         shoulderL:.init(x:0.41,y:0.28), shoulderR:.init(x:0.59,y:0.28),
                         elbowL:.init(x:0.40,y:0.42), elbowR:.init(x:0.60,y:0.42),
                         handL:.init(x:0.41,y:0.55), handR:.init(x:0.59,y:0.55),
                         pelvis:.init(x:0.5,y:0.55), kneeL:.init(x:0.47,y:0.74), kneeR:.init(x:0.53,y:0.74),
                         footL:.init(x:0.47,y:0.92), footR:.init(x:0.53,y:0.92), headR:0.072)
            let b = Pose(head:.init(x:0.5,y:0.13), neck:.init(x:0.5,y:0.23),
                         shoulderL:.init(x:0.41,y:0.26), shoulderR:.init(x:0.59,y:0.26),
                         elbowL:.init(x:0.34,y:0.12), elbowR:.init(x:0.66,y:0.12),
                         handL:.init(x:0.30,y:0.02), handR:.init(x:0.70,y:0.02),
                         pelvis:.init(x:0.5,y:0.53), kneeL:.init(x:0.40,y:0.73), kneeR:.init(x:0.60,y:0.73),
                         footL:.init(x:0.33,y:0.90), footR:.init(x:0.67,y:0.90), headR:0.072)
            return (a, b)
        case .push, .plank:
            let a = Pose(head:.init(x:0.20,y:0.40), neck:.init(x:0.30,y:0.43),
                         shoulderL:.init(x:0.31,y:0.44), shoulderR:.init(x:0.31,y:0.46),
                         elbowL:.init(x:0.30,y:0.62), elbowR:.init(x:0.30,y:0.62),
                         handL:.init(x:0.28,y:0.80), handR:.init(x:0.28,y:0.80),
                         pelvis:.init(x:0.58,y:0.56), kneeL:.init(x:0.74,y:0.64), kneeR:.init(x:0.74,y:0.64),
                         footL:.init(x:0.90,y:0.74), footR:.init(x:0.90,y:0.74), headR:0.062)
            if m == .plank {
                var b = a; b.pelvis.y += 0.02; b.head.y += 0.012; b.neck.y += 0.012
                return (a, b)
            }
            let b = Pose(head:.init(x:0.20,y:0.52), neck:.init(x:0.30,y:0.55),
                         shoulderL:.init(x:0.31,y:0.56), shoulderR:.init(x:0.31,y:0.58),
                         elbowL:.init(x:0.36,y:0.66), elbowR:.init(x:0.36,y:0.66),
                         handL:.init(x:0.28,y:0.80), handR:.init(x:0.28,y:0.80),
                         pelvis:.init(x:0.58,y:0.64), kneeL:.init(x:0.74,y:0.70), kneeR:.init(x:0.74,y:0.70),
                         footL:.init(x:0.90,y:0.78), footR:.init(x:0.90,y:0.78), headR:0.062)
            return (a, b)
        case .pull:
            let a = Pose(head:.init(x:0.5,y:0.22), neck:.init(x:0.5,y:0.30),
                         shoulderL:.init(x:0.42,y:0.30), shoulderR:.init(x:0.58,y:0.30),
                         elbowL:.init(x:0.40,y:0.18), elbowR:.init(x:0.60,y:0.18),
                         handL:.init(x:0.40,y:0.04), handR:.init(x:0.60,y:0.04),
                         pelvis:.init(x:0.5,y:0.56), kneeL:.init(x:0.46,y:0.74), kneeR:.init(x:0.54,y:0.74),
                         footL:.init(x:0.46,y:0.90), footR:.init(x:0.54,y:0.90), headR:0.07)
            let b = Pose(head:.init(x:0.5,y:0.10), neck:.init(x:0.5,y:0.18),
                         shoulderL:.init(x:0.44,y:0.18), shoulderR:.init(x:0.56,y:0.18),
                         elbowL:.init(x:0.42,y:0.12), elbowR:.init(x:0.58,y:0.12),
                         handL:.init(x:0.40,y:0.04), handR:.init(x:0.60,y:0.04),
                         pelvis:.init(x:0.5,y:0.44), kneeL:.init(x:0.46,y:0.62), kneeR:.init(x:0.54,y:0.62),
                         footL:.init(x:0.46,y:0.78), footR:.init(x:0.54,y:0.78), headR:0.07)
            return (a, b)
        case .lunge:
            let a = PoseLibrary.standing
            let b = Pose(head:.init(x:0.5,y:0.28), neck:.init(x:0.5,y:0.38),
                         shoulderL:.init(x:0.39,y:0.41), shoulderR:.init(x:0.61,y:0.41),
                         elbowL:.init(x:0.36,y:0.50), elbowR:.init(x:0.64,y:0.50),
                         handL:.init(x:0.40,y:0.56), handR:.init(x:0.60,y:0.56),
                         pelvis:.init(x:0.5,y:0.66), kneeL:.init(x:0.34,y:0.78), kneeR:.init(x:0.66,y:0.80),
                         footL:.init(x:0.28,y:0.92), footR:.init(x:0.74,y:0.92), headR:0.075)
            return (a, b)
        case .raise:
            let a = PoseLibrary.standing
            var b = PoseLibrary.standing
            b.elbowL = .init(x:0.30,y:0.30); b.elbowR = .init(x:0.70,y:0.30)
            b.handL = .init(x:0.18,y:0.30); b.handR = .init(x:0.82,y:0.30)
            return (a, b)
        case .crunch:
            let a = Pose(head:.init(x:0.22,y:0.66), neck:.init(x:0.31,y:0.66),
                         shoulderL:.init(x:0.32,y:0.66), shoulderR:.init(x:0.33,y:0.68),
                         elbowL:.init(x:0.30,y:0.74), elbowR:.init(x:0.30,y:0.74),
                         handL:.init(x:0.26,y:0.66), handR:.init(x:0.26,y:0.66),
                         pelvis:.init(x:0.55,y:0.70), kneeL:.init(x:0.66,y:0.56), kneeR:.init(x:0.68,y:0.58),
                         footL:.init(x:0.80,y:0.70), footR:.init(x:0.80,y:0.72), headR:0.06)
            let b = Pose(head:.init(x:0.30,y:0.56), neck:.init(x:0.36,y:0.60),
                         shoulderL:.init(x:0.37,y:0.60), shoulderR:.init(x:0.38,y:0.62),
                         elbowL:.init(x:0.34,y:0.66), elbowR:.init(x:0.34,y:0.66),
                         handL:.init(x:0.30,y:0.54), handR:.init(x:0.30,y:0.54),
                         pelvis:.init(x:0.55,y:0.70), kneeL:.init(x:0.66,y:0.56), kneeR:.init(x:0.68,y:0.58),
                         footL:.init(x:0.80,y:0.70), footR:.init(x:0.80,y:0.72), headR:0.06)
            return (a, b)
        }
    }

    static let standing = Pose(head:.init(x:0.5,y:0.15), neck:.init(x:0.5,y:0.25),
                               shoulderL:.init(x:0.39,y:0.28), shoulderR:.init(x:0.61,y:0.28),
                               elbowL:.init(x:0.34,y:0.42), elbowR:.init(x:0.66,y:0.42),
                               handL:.init(x:0.33,y:0.56), handR:.init(x:0.67,y:0.56),
                               pelvis:.init(x:0.5,y:0.55), kneeL:.init(x:0.44,y:0.73), kneeR:.init(x:0.56,y:0.73),
                               footL:.init(x:0.43,y:0.92), footR:.init(x:0.57,y:0.92), headR:0.075)
}

struct TechniqueFigureView: View {
    let motion: MotionType
    var period: Double = 1.7
    var lineWidth: CGFloat = 3.2
    var animate: Bool = true

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !animate)) { ctx in
            Canvas { gc, size in
                let (a, b) = PoseLibrary.keyframes(motion)
                let t: CGFloat
                if animate {
                    let elapsed = ctx.date.timeIntervalSinceReferenceDate
                    let raw = (sin(elapsed / period * 2 * .pi) + 1) / 2   // 0..1..0
                    t = CGFloat(raw)
                } else {
                    t = 0.5
                }
                let pose = Pose.lerp(a, b, easeInOut(t))
                draw(pose, in: gc, size: size)
            }
        }
        .drawingGroup()
    }

    private func easeInOut(_ x: CGFloat) -> CGFloat {
        x < 0.5 ? 2 * x * x : CGFloat(1 - pow(Double(-2 * x + 2), 2) / 2)
    }

    private func draw(_ p: Pose, in gc: GraphicsContext, size: CGSize) {
        let inset: CGFloat = size.width * 0.06
        let w = size.width - inset * 2
        let h = size.height - inset * 2
        func pt(_ c: CGPoint) -> CGPoint { CGPoint(x: inset + c.x * w, y: inset + c.y * h) }

        var bones = Path()
        func seg(_ a: CGPoint, _ b: CGPoint) { bones.move(to: pt(a)); bones.addLine(to: pt(b)) }
        seg(p.neck, p.shoulderL); seg(p.neck, p.shoulderR)
        seg(p.shoulderL, p.elbowL); seg(p.elbowL, p.handL)
        seg(p.shoulderR, p.elbowR); seg(p.elbowR, p.handR)
        seg(p.neck, p.pelvis)
        seg(p.pelvis, p.kneeL); seg(p.kneeL, p.footL)
        seg(p.pelvis, p.kneeR); seg(p.kneeR, p.footR)

        gc.stroke(bones, with: .color(Palette.accent),
                  style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))

        // joints
        for j in [p.shoulderL, p.shoulderR, p.elbowL, p.elbowR, p.handL, p.handR,
                  p.pelvis, p.kneeL, p.kneeR, p.footL, p.footR] {
            let c = pt(j)
            let r = lineWidth * 0.7
            gc.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                    with: .color(Palette.accent))
        }

        // head
        let hc = pt(p.head)
        let hr = p.headR * w
        gc.stroke(Path(ellipseIn: CGRect(x: hc.x - hr, y: hc.y - hr, width: hr * 2, height: hr * 2)),
                  with: .color(Palette.accent),
                  style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

        // ground / floor line for grounded motions
        if motion == .push || motion == .plank {
            var floor = Path()
            floor.move(to: CGPoint(x: inset, y: inset + 0.84 * h))
            floor.addLine(to: CGPoint(x: size.width - inset, y: inset + 0.84 * h))
            gc.stroke(floor, with: .color(Palette.border), style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
        }
    }
}

// MARK: - Ring progress (timer)

struct RingProgress<Center: View>: View {
    var progress: Double
    var color: Color = Palette.accent
    var lineWidth: CGFloat = 12
    @ViewBuilder var center: () -> Center

    var body: some View {
        ZStack {
            Circle().stroke(Palette.surface3, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.0001, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: progress)
            center()
        }
    }
}

// MARK: - Activity bar chart

struct ActivityBars: View {
    let buckets: [DailyBucket]
    var metric: (DailyBucket) -> Int
    var unit: String

    private var maxValue: Int { max(1, buckets.map(metric).max() ?? 1) }

    var body: some View {
        GeometryReader { geo in
            let barCount = max(1, buckets.count)
            let gap: CGFloat = 10
            let barW = (geo.size.width - gap * CGFloat(barCount - 1)) / CGFloat(barCount)
            HStack(alignment: .bottom, spacing: gap) {
                ForEach(buckets) { bucket in
                    let value = metric(bucket)
                    let frac = CGFloat(value) / CGFloat(maxValue)
                    VStack(spacing: 6) {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Palette.surface2)
                                .frame(height: geo.size.height - 22)
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(value > 0 ? Palette.accent : Palette.surface3)
                                .frame(width: barW, height: max(3, frac * (geo.size.height - 22)))
                        }
                        Text(bucket.label)
                            .font(.mono(10, .medium))
                            .foregroundStyle(Palette.textFaint)
                    }
                    .frame(width: barW)
                }
            }
        }
        .frame(height: 150)
    }
}

// MARK: - Weight line chart

struct WeightLineChart: View {
    let points: [(date: Date, value: Double)]

    var body: some View {
        GeometryReader { geo in
            let vals = points.map { $0.value }
            let minV = (vals.min() ?? 0) - 1
            let maxV = (vals.max() ?? 1) + 1
            let span = max(0.001, maxV - minV)
            let stepX = points.count > 1 ? geo.size.width / CGFloat(points.count - 1) : 0

            func pos(_ i: Int) -> CGPoint {
                let x = stepX * CGFloat(i)
                let y = geo.size.height - CGFloat((points[i].value - minV) / span) * geo.size.height
                return CGPoint(x: x, y: y)
            }

            ZStack {
                // area
                Path { p in
                    guard points.count > 1 else { return }
                    p.move(to: CGPoint(x: 0, y: geo.size.height))
                    for i in points.indices { p.addLine(to: pos(i)) }
                    p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                    p.closeSubpath()
                }
                .fill(LinearGradient(colors: [Palette.accent.opacity(0.22), .clear],
                                     startPoint: .top, endPoint: .bottom))
                // line
                Path { p in
                    guard points.count > 1 else { return }
                    p.move(to: pos(0))
                    for i in points.indices.dropFirst() { p.addLine(to: pos(i)) }
                }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                // dots
                ForEach(points.indices, id: \.self) { i in
                    Circle().fill(Palette.accent).frame(width: 7, height: 7).position(pos(i))
                }
            }
        }
        .frame(height: 130)
    }
}

// MARK: - Small building blocks

struct FilterChip: View {
    let title: String
    let selected: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(selected ? Palette.bg : Palette.textMuted)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(selected ? Palette.accent : Palette.surface2)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(selected ? Color.clear : Palette.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    let eyebrow: String
    let title: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(eyebrow).eyebrow()
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Palette.text)
        }
    }
}

struct Tag: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.mono(10, .semibold))
            .tracking(0.8)
            .foregroundStyle(Palette.accentDim)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Palette.accentDeep)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

struct StatTile: View {
    let value: String
    let unit: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            (Text(value).font(.mono(26, .bold)).foregroundStyle(Palette.text)
             + Text(" \(unit)").font(.mono(12, .medium)).foregroundStyle(Palette.textMuted))
            Text(label.uppercased())
                .font(.mono(10, .medium)).tracking(1).foregroundStyle(Palette.textFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 16)
    }
}

struct EmptyState: View {
    let systemIcon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(Palette.surface2).frame(width: 72, height: 72)
                Image(systemName: systemIcon)
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(Palette.accentDim)
            }
            VStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.text)
                Text(message)
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.textMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(AccentButtonStyle(fullWidth: false))
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .padding(.horizontal, 24)
    }
}

// MARK: - Muscle group glyph (simple line icon, no SF dependency for the catalog)

struct GroupGlyph: View {
    let group: MuscleGroup
    var size: CGFloat = 22
    private var symbol: String {
        switch group {
        case .chest: return "figure.arms.open"
        case .back: return "figure.strengthtraining.functional"
        case .legs: return "figure.run"
        case .shoulders: return "figure.cooldown"
        case .arms: return "dumbbell"
        case .core: return "figure.core.training"
        }
    }
    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size, weight: .regular))
            .foregroundStyle(Palette.accentDim)
    }
}
