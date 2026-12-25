import Foundation

public enum Category: String, CaseIterable, Sendable {
    case brew = "Homebrew"
    case python = "Python"
    case go = "Go"

    public var folder: String {
        switch self {
        case .brew: "Library/Caches/Homebrew/downloads"
        case .python: "Library/Caches/pip/wheels"
        case .go: "Library/Caches/go-build"
        }
    }

    var buckets: [Int] {
        switch self {
        case .brew: []
        case .python: [2, 2, 2, 56]
        case .go: [2]
        }
    }

    func accepts(_ name: String, bucket: String) -> Bool {
        guard name.first?.isLetter == true || name.first?.isNumber == true,
              name.utf8.allSatisfy({ byte in
                  (48...57).contains(byte) || (65...90).contains(byte) ||
                  (97...122).contains(byte) || [43, 45, 46, 64, 95].contains(byte)
              }) else { return false }
        switch self {
        case .brew:
            return name.prefix(64).allSatisfy(\.isHexDigit) &&
                name.dropFirst(64).hasPrefix("--") &&
                [".tar.gz", ".tar.xz", ".tar.bz2", ".zip", ".tgz"].contains(where: name.hasSuffix)
        case .python:
            return name.hasSuffix(".whl") && name.split(separator: "-").count >= 5
        case .go:
            return name.count == 66 && name.hasPrefix(bucket) &&
                name.prefix(64).allSatisfy(\.isHexDigit) && name.hasSuffix("-d")
        }
    }
}
