import SwiftUI
import SweepCore

struct ScopeList: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach(SweepCore.Category.allCases, id: \.self) { category in
                Divider()
                HStack(spacing: 16) {
                    Image(systemName: category.symbol).font(.title2).frame(width: 26)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.rawValue).font(.headline)
                        Text(category.description).foregroundStyle(Ink.dim)
                    }
                    Spacer()
                    Text("~/" + category.folder)
                        .font(.system(.callout, design: .monospaced))
                        .foregroundStyle(Ink.dim)
                        .textSelection(.enabled)
                }
                .padding(.vertical, 13)
            }
            Spacer(minLength: 0)
        }
    }
}
