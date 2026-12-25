import SwiftUI
import SweepCore

struct ReviewRow: View {
    let item: Artifact
    @Binding var expanded: String?
    let demo: Bool
    @State private var hovering = false

    private var displayName: String {
        guard item.category == .go else { return item.name }
        return tr("Build object", "Объект сборки") + "   " + item.name.prefix(10) + "…" + item.name.suffix(8)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                expanded = expanded == item.id ? nil : item.id
            } label: {
                HStack(spacing: 13) {
                    Image(systemName: item.category.symbol).font(.body).frame(width: 22)
                    Text(item.category.rawValue).foregroundStyle(Ink.dim).frame(width: 88, alignment: .leading)
                    Text(displayName).lineLimit(1).truncationMode(.middle)
                    Spacer(minLength: 20)
                    Text(sizeLabel(item.bytes)).font(.system(.body, design: .monospaced))
                    Image(systemName: expanded == item.id ? "chevron.down" : "chevron.right")
                        .font(.caption).foregroundStyle(Ink.dim).frame(width: 14)
                }
                .padding(.horizontal, 8)
                .frame(height: 43)
                .background(Color.white.opacity(hovering ? 0.06 : 0))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
            .accessibilityHint(tr("Toggle path and exact size", "Показать или скрыть путь и точный размер"))
            if expanded == item.id {
                VStack(alignment: .leading, spacing: 7) {
                    Text((demo ? tr("Example", "Пример") + "   ·   " : "") + item.category.description +
                         "   ·   " + item.bytes.formatted() + tr(" bytes", " байт"))
                    Text("~/" + item.path).font(.system(.callout, design: .monospaced))
                }
                .foregroundStyle(Ink.dim)
                .textSelection(.enabled)
                .padding(.leading, 43)
                .padding(.bottom, 15)
            }
        }
    }
}
