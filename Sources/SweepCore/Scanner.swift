import Darwin
import Foundation

/// Enumerate metadata via directory descriptors. Never open a candidate file.
public struct CacheScanner: Sendable {
    let home: URL
    let entryLimit: Int
    let itemLimit: Int

    public init() {
        self.init(home: FileManager.default.homeDirectoryForCurrentUser)
    }

    init(home: URL, entryLimit: Int = 12_000, itemLimit: Int = 1_000) {
        self.home = home
        self.entryLimit = entryLimit
        self.itemLimit = itemLimit
    }

    public func scan() -> Report {
        var report = Report()
        let deadline = ContinuousClock.now.advanced(by: .seconds(5))
        for category in Category.allCases {
            if report.truncated { break }
            let path = home.path + "/" + category.folder
            // macOS rejects symbolic links anywhere in this absolute path.
            let descriptor = open(path, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW_ANY)
            if descriptor < 0 {
                if errno != ENOENT { report.unavailable.insert(category) }
                continue
            }
            walk(descriptor, category, category.folder, depth: 0, deadline: deadline, report: &report)
        }
        report.items.sort {
            $0.bytes == $1.bytes ? $0.path < $1.path : $0.bytes > $1.bytes
        }
        return report
    }

    private func walk(_ fd: Int32, _ category: Category, _ path: String,
                      depth: Int, deadline: ContinuousClock.Instant, report: inout Report) {
        guard let directory = fdopendir(fd) else {
            close(fd)
            report.unavailable.insert(category)
            return
        }
        defer { closedir(directory) }
        let sizes = category.buckets
        while !report.truncated {
            if Task.isCancelled || ContinuousClock.now >= deadline ||
                report.inspected >= entryLimit || report.items.count >= itemLimit {
                report.truncated = true
                return
            }
            errno = 0
            guard let pointer = readdir(directory) else {
                if errno != 0 { report.unavailable.insert(category) }
                return
            }
            var entry = pointer.pointee
            let count = Int(entry.d_namlen)
            let name = withUnsafeBytes(of: &entry.d_name) {
                String(decoding: $0.prefix(count), as: UTF8.self)
            }
            if name == "." || name == ".." { continue }
            report.inspected += 1
            if depth < sizes.count {
                guard name.utf8.count == sizes[depth], name.allSatisfy(\.isHexDigit) else { continue }
                let child = openat(fd, name, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
                guard child >= 0 else {
                    report.unavailable.insert(category)
                    continue
                }
                walk(child, category, path + "/" + name, depth: depth + 1, deadline: deadline, report: &report)
                continue
            }
            let bucket = String(path.split(separator: "/").last ?? "")
            guard category.accepts(name, bucket: bucket) else { continue }
            var info = stat()
            guard fstatat(fd, name, &info, AT_SYMLINK_NOFOLLOW) == 0 else {
                report.unavailable.insert(category)
                continue
            }
            guard info.st_mode & S_IFMT == S_IFREG, info.st_uid == getuid(),
                  info.st_nlink == 1, info.st_size > 0, info.st_size <= 1 << 50 else { continue }
            report.items.append(Artifact(category: category, path: path + "/" + name, bytes: info.st_size))
        }
    }
}
