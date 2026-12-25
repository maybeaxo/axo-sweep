import SwiftUI
import SweepCore

struct Review: View {
    let report: Report
    let demo: Bool
    @State private var filter: SweepCore.Category?
    @State private var expanded: String?

    @State private var query = ""

    var body: some View {
        let selection = report.filtered(category: filter, query: query)
        VStack(alignment: .leading, spacing: 0) {
            if report.partial {
                Text(warning)
                    .foregroundStyle(Ink.signal)
                    .font(.callout)
                    .padding(.bottom, 8)
            }
            HStack(spacing: 23) {
                tab(nil, tr("All files", "Все файлы"))
                ForEach(SweepCore.Category.allCases, id: \.self) { category in
                    tab(category, category.rawValue)
                }
                Spacer()
                Text(filter == nil && query.isEmpty ? tr("Largest first", "Сначала крупные") : "\(selection.items.count)  ·  " + sizeLabel(selection.total))
                    .foregroundStyle(Ink.dim)
                    .font(.callout)
                SearchField(query: $query)
            }
            .padding(.bottom, 11)
            Divider()
            if selection.items.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray").font(.title)
                    Text(tr("No matching files in the checked entries.",
                            "Среди проверенных записей нет подходящих файлов."))
                }
                .foregroundStyle(Ink.dim)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(selection.items) { item in
                            ReviewRow(item: item, expanded: $expanded, demo: demo)
                            Divider()
                        }
                    }
                }
                .id(filter)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func tab(_ category: SweepCore.Category?, _ title: String) -> some View {
        let count = category.map { key in report.items.filter { $0.category == key }.count } ?? report.items.count
        return Button {
            expanded = nil
            filter = category
        } label: {
            HStack(spacing: 6) {
                Text(title)
                Text("\(count)").monospacedDigit()
            }
            .font(.headline)
            .foregroundStyle(category == filter ? Ink.paper : Ink.dim)
            .padding(.vertical, 5)
            .overlay(alignment: .bottom) {
                if category == filter { Capsule().fill(Ink.signal).frame(height: 2) }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(category == filter ? .isSelected : [])
    }

    private var warning: String {
        var issues = [String]()
        if report.truncated { issues.append(tr("Scan limit reached.", "Достигнут лимит проверки.")) }
        if !report.unavailable.isEmpty {
            issues.append(tr("Skipped inaccessible paths in ", "Пропущены недоступные пути в ") +
                          report.unavailable.map(\.rawValue).sorted().joined(separator: ", "))
        }
        return tr("Partial results. ", "Неполные результаты. ") + issues.joined(separator: " ")
    }
}
