import AppKit

// Recreate the orbital motif at each scale, with a simpler silhouette at 16 pt.
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = size * scale
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                                            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                            isPlanar: false, colorSpaceName: .deviceRGB,
                                            bytesPerRow: 0, bitsPerPixel: 0),
              let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else { fatalError() }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = graphics
        let context = graphics.cgContext
        let unit = CGFloat(pixels) / 1024
        context.scaleBy(x: unit, y: unit)
        let tile = NSBezierPath(roundedRect: NSRect(x: 96, y: 96, width: 832, height: 832),
                                xRadius: 190, yRadius: 190)
        NSGradient(starting: NSColor(white: 0.19, alpha: 1), ending: .black)?.draw(in: tile, angle: -70)
        NSColor(white: 0.42, alpha: 1).setStroke()
        tile.lineWidth = 5
        tile.stroke()
        context.translateBy(x: 512, y: 512)
        context.rotate(by: 0.49)
        let steps = pixels < 64 ? 16 : 54
        for index in 0..<steps {
            let t = -Double.pi / 2 + Double((index + 1) / 2) * Double.pi * 2 / Double(steps)
                * (index.isMultiple(of: 2) ? -1 : 1)
            context.saveGState()
            context.translateBy(x: 247 * cos(t), y: 144 * sin(t))
            context.rotate(by: -0.5 * sin(t))
            context.addEllipse(in: CGRect(x: -98, y: -114, width: 196, height: 228))
            context.setFillColor(NSColor(white: 0.065, alpha: 1).cgColor)
            context.setStrokeColor(NSColor(white: 0.81 + 0.19 * cos(2 * t), alpha: 1).cgColor)
            context.setLineWidth(pixels < 64 ? 43 : 12)
            context.drawPath(using: .fillStroke)
            context.restoreGState()
        }
        NSGraphicsContext.restoreGraphicsState()
        let suffix = scale == 1 ? "" : "@2x"
        let file = ".build/Sweep.iconset/icon_\(size)x\(size)\(suffix).png"
        try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: file))
    }
}
