import Darwin
import Foundation

public enum Pressure: Sendable {
    case unknown, normal, warning, critical

    init(raw: Int32) {
        switch raw {
        case 1: self = .normal
        case 2: self = .warning
        case 4: self = .critical
        default: self = .unknown
        }
    }
}

public struct Snapshot: Sendable {
    public let pressure: Pressure
    public let ramGiB: UInt64
    public let free: Int64?
    public let capacity: Int64?
    public let uptime: Int

    public static let demo = Snapshot(pressure: .normal, ramGiB: 16,
                                     free: 186_400_000_000, capacity: 494_380_000_000,
                                     uptime: 207_900)

    public static func read() -> Snapshot {
        var raw: Int32 = 0
        var size = MemoryLayout.size(ofValue: raw)
        let valid = sysctlbyname("kern.memorystatus_vm_pressure_level", &raw, &size, nil, 0) == 0
        let home = FileManager.default.homeDirectoryForCurrentUser
        let values = try? home.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
        let process = ProcessInfo.processInfo
        return Snapshot(pressure: valid ? Pressure(raw: raw) : .unknown,
                        ramGiB: process.physicalMemory >> 30,
                        free: values?.volumeAvailableCapacity.map(Int64.init),
                        capacity: values?.volumeTotalCapacity.map(Int64.init),
                        uptime: Int(process.systemUptime))
    }
}
