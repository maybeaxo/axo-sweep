import Foundation

public struct Artifact: Identifiable, Sendable {
    public let category: Category
    public let path: String
    public let bytes: Int64
    public var id: String { path }
    public var name: String {
        let leaf = path.split(separator: "/").last ?? ""
        return String(category == .brew ? leaf.dropFirst(66) : leaf)
    }
}

public struct Report: Sendable {
    public internal(set) var items: [Artifact] = []
    public internal(set) var unavailable: Set<Category> = []
    public internal(set) var inspected = 0
    public internal(set) var truncated = false
    public var partial: Bool { truncated || !unavailable.isEmpty }
    public var total: Int64 { items.reduce(0) { $0 + $1.bytes } }

    public static let demo: Report = {
        var report = Report()
        for (index, row) in ([
            (Category.brew, "llvm-20.1.arm64.bottle.tar.gz", 618_700_800),
            (.python, "scipy-1.15-cp312-cp312-macosx_arm64.whl", 37_810_176),
            (.brew, "ffmpeg-7.1.arm64.bottle.tar.gz", 24_002_560),
            (.go, "", 18_718_720),
            (.python, "numpy-2.2-cp312-cp312-macosx_arm64.whl", 15_997_952),
            (.go, "", 9_830_400)
        ] as [(Category, String, Int64)]).enumerated() {
            let hash = String(repeating: String(index + 1), count: 64)
            let leaf: String
            switch row.0 {
            case .brew: leaf = hash + "--" + row.1
            case .python: leaf = "aa/bb/cc/" + hash.prefix(56) + "/" + row.1
            case .go: leaf = hash.prefix(2) + "/" + hash + "-d"
            }
            report.items.append(Artifact(category: row.0, path: row.0.folder + "/" + leaf, bytes: row.2))
        }
        report.inspected = 43
        return report
    }()
}

extension Report {
    public func filtered(category: Category?, query: String) -> Report {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var subset = self
        subset.items = items.filter { item in
            (category == nil || item.category == category) &&
                (term.isEmpty || item.name.localizedCaseInsensitiveContains(term))
        }
        return subset
    }
}
