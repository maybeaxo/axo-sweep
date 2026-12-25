import SwiftUI

/// A tilted loop of cross sections. Draw the far slices before the near ones.
struct Orbit: View, Animatable {
    nonisolated var phase: Double

    nonisolated var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 400, size.height / 270)
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: scale, y: scale)
            context.rotate(by: .degrees(-19))
            let tilt = 0.43 + 0.09 * cos(phase)
            let edge = sqrt(1 - tilt * tilt)
            for i in 0..<112 {
                let t = -Double.pi / 2 + Double((i + 1) / 2) * Double.pi / 56 * (i.isMultiple(of: 2) ? -1 : 1)
                let twist = 2 * t + phase
                let radius = 128 + 9 * sin(twist)
                let z = 14 * sin(3 * t + phase)
                let cx = radius * cos(t)
                let cy = radius * sin(t) * tilt + z * edge
                let w = 46 + 10 * cos(twist)
                let h = 47 + 13 * sin(twist)
                let section = Path(ellipseIn: CGRect(x: -1, y: -1, width: 2, height: 2))
                    .applying(CGAffineTransform(a: w * cos(t), b: w * sin(t) * tilt,
                                                c: 10 * sin(twist), d: h * edge, tx: cx, ty: cy))
                let light = 0.50 + 0.45 * cos(2 * t - phase - 0.35)
                context.fill(section, with: .color(Ink.base.opacity(0.73)))
                let top = CGPoint(x: cx, y: cy - h)
                let bottom = CGPoint(x: cx, y: cy + h)
                let gradient = Gradient(colors: [
                    .white.opacity(0.96), .white.opacity(0.22 + 0.64 * light),
                    .white.opacity(0.14), .white.opacity(0.57 + 0.37 * light)
                ])
                context.stroke(section, with: .linearGradient(gradient, startPoint: top, endPoint: bottom),
                               lineWidth: 0.8 + light * 0.8)
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
