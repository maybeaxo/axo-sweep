import AppKit
import SwiftUI
import SweepUI

// Snapshot only this offscreen view, never the desktop or a real scan.
let application = NSApplication.shared
let view = NSHostingView(rootView: Dashboard(demo: true)
    .frame(width: 980, height: 750)
    .environment(\.colorScheme, .dark))
let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 750),
                      styleMask: [.borderless], backing: .buffered, defer: false)
window.appearance = NSAppearance(named: .darkAqua)
window.contentView = view
window.layoutIfNeeded()
RunLoop.current.run(until: Date().addingTimeInterval(0.35))
guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
    fatalError("Cannot create preview")
}
view.cacheDisplay(in: view.bounds, to: rep)
guard let data = rep.representation(using: .png, properties: [:]) else {
    fatalError("PNG encoding failed")
}
// Keep only PNG image data and the color profile. Drop EXIF and text fields.
var output = Data(data.prefix(8))
var cursor = 8
while cursor + 12 <= data.count {
    let length = data[cursor..<(cursor + 4)].reduce(0) { ($0 << 8) | Int($1) }
    let end = cursor + 12 + length
    guard end <= data.count else { fatalError("Invalid PNG") }
    let kind = String(decoding: data[(cursor + 4)..<(cursor + 8)], as: UTF8.self)
    if ["IHDR", "PLTE", "IDAT", "IEND", "iCCP", "cICP", "sRGB", "tRNS"].contains(kind) {
        output.append(data[cursor..<end])
    }
    cursor = end
}
try output.write(to: URL(fileURLWithPath: "Docs/demo.png"), options: .atomic)
