import SwiftUI
import SweepCore

struct Overview: View {
    let snapshot: Snapshot?
    let scanning: Bool
    let turns: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Label(tr("Available on disk", "Свободно на диске"), systemImage: "internaldrive")
                    .font(.headline)
                    .foregroundStyle(Ink.dim)
                Text(snapshot?.free.map(sizeLabel) ?? "—")
                    .font(.system(size: 66, weight: .medium))
                    .tracking(-2.8)
                    .lineLimit(1)
                    .minimumScaleFactor(0.58)
                    .monospacedDigit()
                    .padding(.top, 6)
                if let free = snapshot?.free, let total = snapshot?.capacity, total > 0 {
                    let ratio = max(0, min(1, 1 - Double(free) / Double(total)))
                    StorageGauge(fractionUsed: ratio)
                    HStack {
                        Text(ratio.formatted(.percent.precision(.fractionLength(0))) + tr(" used", " занято"))
                        Spacer()
                        Text(sizeLabel(total) + tr(" total", " всего"))
                    }
                    .font(.callout)
                    .foregroundStyle(Ink.dim)
                } else {
                    Text(tr("Capacity unavailable", "Объём диска недоступен"))
                        .foregroundStyle(Ink.dim).padding(.top, 14)
                }
                HStack(spacing: 10) {
                    Metric(title: tr("Memory pressure", "Нагрузка на память"),
                           value: snapshot?.pressure.description ?? "—", status: true)
                        .frame(minWidth: 162)
                        .help(tr("macOS memory pressure level", "Уровень нагрузки на память по данным macOS"))
                    Metric(title: tr("Physical RAM", "Память"),
                           value: snapshot.map { "\($0.ramGiB) " + tr("GiB", "ГиБ") } ?? "—")
                    Metric(title: tr("Uptime", "Время работы"), value: uptime)
                }
                .padding(.top, 18)
            }
            .frame(maxWidth: 480, alignment: .leading)
            .layoutPriority(1)
            Spacer(minLength: 16)
            TimelineView(.animation(minimumInterval: 1 / 24, paused: !scanning || reduceMotion)) { tick in
                let delta = scanning && !reduceMotion ? tick.date.timeIntervalSinceReferenceDate
                    .truncatingRemainder(dividingBy: .pi) * 2 : 0
                Orbit(phase: reduceMotion ? 0 : Double(turns) * .pi / 2 + delta)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.85), value: turns)
            }
            .frame(minWidth: 308, idealWidth: 414, maxWidth: .infinity, maxHeight: 274)
        }
        .frame(height: 270)
    }

    private var uptime: String {
        guard let seconds = snapshot?.uptime else { return "—" }
        let minutes = seconds / 60
        let hours = minutes / 60
        if hours >= 24 { return "\(hours / 24)" + tr("d ", "д ") + "\(hours % 24)" + tr("h", "ч") }
        return "\(hours)" + tr("h ", "ч ") + "\(minutes % 60)" + tr("m", "м")
    }
}
