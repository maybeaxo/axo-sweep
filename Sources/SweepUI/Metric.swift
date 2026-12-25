import SwiftUI

struct Metric: View {
    let title: String
    let value: String
    var status = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.callout).foregroundStyle(status ? Ink.signal : Ink.dim)
            HStack(spacing: 6) {
                if status {
                    Image(systemName: "waveform.path.ecg").foregroundStyle(Ink.signal)
                        .accessibilityHidden(true)
                }
                Text(value).font(.system(size: 19, weight: .medium)).monospacedDigit()
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.78)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((status ? Ink.signal : .white).opacity(status ? 0.105 : 0.055),
                    in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke((status ? Ink.signal : .white).opacity(status ? 0.20 : 0.085))
        }
        .accessibilityElement(children: .combine)
    }
}
