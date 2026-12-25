import SwiftUI

struct SearchField: View {
    @Binding var query: String
    @FocusState private var active: Bool

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass").foregroundStyle(Ink.dim)
            TextField(tr("File name", "Имя файла"), text: $query)
                .textFieldStyle(.plain)
                .focused($active)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tr("Clear search", "Сбросить поиск"))
            }
        }
        .padding(.horizontal, 12)
        .frame(width: 174, height: 30)
        .background(.white.opacity(0.075), in: Capsule())
        .overlay { Capsule().stroke(active ? Ink.signal : Ink.hairline) }
    }
}
