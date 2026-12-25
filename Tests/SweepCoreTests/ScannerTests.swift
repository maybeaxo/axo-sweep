import Foundation
import Testing
@testable import SweepCore

private let digest = String(repeating: "a", count: 64)
private let brew = "Library/Caches/Homebrew/downloads/"
private let wheel = "Library/Caches/pip/wheels/aa/bb/cc/" + String(repeating: "0", count: 56) + "/"
private let go = "Library/Caches/go-build/aa/"

private func fixture(_ test: (URL) throws -> Void) throws {
    let dir = URL(fileURLWithPath: "/private/tmp", isDirectory: true)
        .appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: dir) }
    try test(dir)
}

private func put(_ path: String, _ root: URL, bytes: Int = 17) throws {
    let url = root.appendingPathComponent(path)
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try Data(repeating: 7, count: bytes).write(to: url)
}

@Test func onlyKnownArtifactsWithLogicalSizes() throws {
    try fixture { root in
        let valid = brew + digest + "--tool.tar.gz"
        try put(valid, root, bytes: 42)
        try put(wheel + "tool-1.0-py3-none-any.whl", root)
        try put(go + digest + "-d", root)
        try put(go + digest + "-a", root)
        try put(brew + "unknown.zip", root)
        try put(brew + digest + "--partial.zip.incomplete", root)
        try put("Library/Caches/unrelated/" + digest + "--secret.zip", root)
        let result = CacheScanner(home: root).scan()
        #expect(result.items.map(\.bytes) == [42, 17, 17])
        #expect(result.total == 76)
        #expect(result.items.first?.path == valid)
        #expect(Set(result.items.map(\.category)) == Set(Category.allCases))
        #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent(valid).path))
    }
}

@Test func rejectsLinksAtLeafAndDirectory() throws {
    try fixture { root in
        let fm = FileManager.default
        try put("outside/" + digest + "-d", root)
        try put(brew + "plain", root)
        let outside = root.appendingPathComponent("outside")
        let file = outside.appendingPathComponent(digest + "-d")
        try fm.createSymbolicLink(at: root.appendingPathComponent(brew + digest + "--valid.zip"), withDestinationURL: file)
        try fm.linkItem(at: file, to: root.appendingPathComponent(brew + digest + "--other.zip"))
        try fm.createDirectory(at: root.appendingPathComponent("Library/Caches/go-build"), withIntermediateDirectories: true)
        try fm.createSymbolicLink(at: root.appendingPathComponent("Library/Caches/go-build/aa"), withDestinationURL: outside)
        #expect(CacheScanner(home: root).scan().items.isEmpty)
    }
}

@Test func rejectsLinkedCacheRoot() throws {
    try fixture { root in
        try put("alt/Caches/Homebrew/downloads/" + digest + "--test.zip", root)
        try FileManager.default.createSymbolicLink(at: root.appendingPathComponent("Library"), withDestinationURL: root.appendingPathComponent("alt"))
        let result = CacheScanner(home: root).scan()
        #expect(result.items.isEmpty)
        #expect(result.unavailable.count == 3)
    }
}

@Test func boundsEnumerationAndResults() throws {
    try fixture { root in
        for index in 0..<8 { try put(brew + digest + "--test\(index).zip", root) }
        let result = CacheScanner(home: root, entryLimit: 3).scan()
        #expect(result.inspected <= 3)
        #expect(result.partial)
        let capped = CacheScanner(home: root, itemLimit: 2).scan()
        #expect(capped.items.count == 2)
        #expect(capped.partial)
    }
}

@Test func safeEmptyStateAndDemo() throws {
    try fixture { root in
        let empty = CacheScanner(home: root).scan()
        #expect(empty.items.isEmpty)
        #expect(empty.unavailable.isEmpty)
        #expect(!empty.partial)
        #expect(Report.demo.items.count > 3)
        #expect(Report.demo.total > 0)
    }
}

@Test func pressureUnknownIsNeverNormal() {
    #expect(Pressure(raw: 0) == .unknown)
    #expect(Pressure(raw: 1) == .normal)
    #expect(Pressure(raw: 2) == .warning)
    #expect(Pressure(raw: 4) == .critical)
    #expect(Pressure(raw: 17) == .unknown)
}

@Test func filteredReviewRecalculatesSize() {
    let report = Report.demo
    let filtered = report.filtered(category: .python, query: "  NUMpy ")
    #expect(filtered.items.map(\.name) == ["numpy-2.2-cp312-cp312-macosx_arm64.whl"])
    #expect(filtered.total == 15_997_952)
    #expect(report.filtered(category: .brew, query: "numpy").items.isEmpty)
    #expect(report.filtered(category: nil, query: "   ").total == report.total)
    #expect(report.filtered(category: .go, query: "").items.count == 2)
}

@Test func excludesUnexpectedBucketNamesAndIncompleteFiles() throws {
    try fixture { root in
        try put("Library/Caches/go-build/ab/" + digest + "-d", root)
        try put("Library/Caches/go-build/aaa/" + digest + "-d", root)
        try put(brew + digest + "--unfinished.zip", root, bytes: 0)
        try put(brew + digest + "--misleading\u{202e}.zip", root)
        try put(wheel + "unrecognized.whl", root)
        try put("Library/Caches/pip/wheels/aa/notes/project-0.1-py3-none-any.whl", root)
        #expect(CacheScanner(home: root).scan().items.isEmpty)
    }
}
