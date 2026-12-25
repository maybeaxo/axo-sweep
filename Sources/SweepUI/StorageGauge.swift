import SwiftUI

struct StorageGauge: View {
    let fractionUsed: Double

    var body: some View {
        Canvas { context, size in
            let region = CGRect(origin: .zero, size: size)
            context.clip(to: Path(roundedRect: region, cornerRadius: 4))
            context.fill(Path(region), with: .color(Ink.signal.opacity(0.13)))
            var stripes = Path()
            for x in stride(from: -size.height, through: size.width, by: 6) {
                stripes.move(to: CGPoint(x: x, y: size.height))
                stripes.addLine(to: CGPoint(x: x + size.height * 0.62, y: 0))
            }
            context.stroke(stripes, with: .color(Ink.signal.opacity(0.70)), lineWidth: 1.6)
            let used = CGRect(x: 0, y: 0, width: size.width * fractionUsed, height: size.height)
            context.fill(Path(used), with: .color(Ink.paper))
        }
        .frame(height: 13)
        .padding(.vertical, 10)
        .accessibilityHidden(true)
    }
}
