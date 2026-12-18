import AppKit

// SubnetCalc app icon — "Subnet Slices"
// A segmented ring representing subnet/VLSM allocation: one slice is active,
// the others are muted. Designed to stay readable down to 16x16.

let canvas: CGFloat = 1024

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(
        red: CGFloat((hex >> 16) & 0xFF) / 255.0,
        green: CGFloat((hex >> 8) & 0xFF) / 255.0,
        blue: CGFloat(hex & 0xFF) / 255.0,
        alpha: alpha
    )
}

let navyTop = color(0x1B5AA0)
let navyBottom = color(0x07182E)
let accent = color(0x4CC9F0)
let accentLight = color(0x8DEEFF)
let accentDeep = color(0x149FD4)
let muted1 = color(0x2D5A8C)
let muted2 = color(0x244A77)
let muted3 = color(0x1B3A5E)

func drawSquircleBackground(in ctx: CGContext, rect: NSRect) {
    let radius: CGFloat = 185
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // Drop shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -22), blur: 38,
                  color: NSColor.black.withAlphaComponent(0.35).cgColor)
    ctx.addPath(path)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()

    // Deep navy gradient body
    NSGradient(starting: navyBottom, ending: navyTop)!.draw(in: rect, angle: 90)

    // Soft glow behind the glyph
    let glow = NSGradient(colors: [accent.withAlphaComponent(0.18), accent.withAlphaComponent(0.0)])!
    glow.draw(in: NSRect(x: rect.midX - 340, y: rect.midY - 340, width: 680, height: 680),
              relativeCenterPosition: .zero)

    // Subtle top sheen
    let sheen = NSGradient(colors: [NSColor.white.withAlphaComponent(0.15),
                                    NSColor.white.withAlphaComponent(0.0)])!
    sheen.draw(in: NSRect(x: rect.minX, y: rect.midY, width: rect.width, height: rect.height / 2),
               angle: -90)

    // Inner border
    ctx.addPath(path)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.10).cgColor)
    ctx.setLineWidth(3)
    ctx.strokePath()
    ctx.restoreGState()
}

func renderIcon(size: CGFloat) -> NSImage {
    let img = NSImage(size: NSSize(width: size, height: size))
    img.lockFocus()
    guard let ctx = NSGraphicsContext.current?.cgContext else { fatalError("No graphics context") }
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    let scale = size / canvas
    ctx.scaleBy(x: scale, y: scale)

    let margin: CGFloat = 100
    let rect = NSRect(x: margin, y: margin, width: canvas - margin * 2, height: canvas - margin * 2)
    drawSquircleBackground(in: ctx, rect: rect)

    let center = CGPoint(x: rect.midX, y: rect.midY)

    if size <= 64 {
        // Simplified glyph for small sizes: solid pie with one highlighted slice.
        // Thin gaps and the center hub turn into noise below 64 px.
        let radius: CGFloat = 258
        let circleRect = NSRect(x: center.x - radius, y: center.y - radius,
                                width: radius * 2, height: radius * 2)
        let circle = CGPath(ellipseIn: circleRect, transform: nil)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20,
                      color: NSColor.black.withAlphaComponent(0.30).cgColor)
        ctx.addPath(circle)
        ctx.setFillColor(muted2.cgColor)
        ctx.fillPath()
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(circle)
        ctx.clip()
        NSGradient(starting: muted3, ending: muted1)!.draw(in: circleRect, angle: 90)

        let start = CGFloat.pi / 2
        let sweep = 0.40 * 2 * .pi
        let wedge = CGMutablePath()
        wedge.move(to: center)
        wedge.addArc(center: center, radius: radius, startAngle: start,
                     endAngle: start + sweep, clockwise: false)
        wedge.closeSubpath()

        ctx.addPath(wedge)
        ctx.clip()
        NSGradient(starting: accentDeep, ending: accentLight)!.draw(in: circleRect, angle: -70)
        ctx.restoreGState()

        ctx.addPath(circle)
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.16).cgColor)
        ctx.setLineWidth(4)
        ctx.strokePath()
    } else {
        let outer: CGFloat = 252
        let inner: CGFloat = 118
        let gap: CGFloat = 0.078 // radians between slices
        let shares: [CGFloat] = [0.40, 0.30, 0.20, 0.10]
        let fills = [accent, muted1, muted2, muted3]
        var start = CGFloat.pi / 2

        for (index, share) in shares.enumerated() {
            let sweep = share * 2 * .pi
            let a0 = start + gap / 2
            let a1 = start + sweep - gap / 2
            start += sweep

            let slice = CGMutablePath()
            slice.addArc(center: center, radius: outer, startAngle: a0, endAngle: a1, clockwise: false)
            slice.addArc(center: center, radius: inner, startAngle: a1, endAngle: a0, clockwise: true)
            slice.closeSubpath()

            ctx.saveGState()
            if index == 0 {
                ctx.setShadow(offset: .zero, blur: 30, color: accent.withAlphaComponent(0.65).cgColor)
            }
            ctx.addPath(slice)
            ctx.clip()

            let top = index == 0 ? accentLight : fills[index].blended(withFraction: 0.16, of: .white)!
            let bottom = index == 0 ? accentDeep : fills[index]
            NSGradient(starting: bottom, ending: top)!.draw(
                in: NSRect(x: center.x - outer, y: center.y - outer, width: outer * 2, height: outer * 2),
                angle: -70
            )

            ctx.addPath(slice)
            ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.18).cgColor)
            ctx.setLineWidth(3)
            ctx.strokePath()
            ctx.restoreGState()
        }

        // Center hub
        let hubRect = NSRect(x: center.x - 54, y: center.y - 54, width: 108, height: 108)
        let hub = CGPath(ellipseIn: hubRect, transform: nil)

        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: 18, color: NSColor.black.withAlphaComponent(0.35).cgColor)
        ctx.addPath(hub)
        ctx.setFillColor(color(0x0B2442).cgColor)
        ctx.fillPath()
        ctx.restoreGState()

        ctx.addPath(hub)
        ctx.setStrokeColor(accent.withAlphaComponent(0.55).cgColor)
        ctx.setLineWidth(4)
        ctx.strokePath()

        ctx.setFillColor(accent.cgColor)
        ctx.fillEllipse(in: NSRect(x: center.x - 13, y: center.y - 13, width: 26, height: 26))
    }

    img.unlockFocus()
    return img
}

let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

let iconsetDir = "AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

for (filename, size) in sizes {
    let img = renderIcon(size: size)
    guard let tiff = img.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else { continue }
    try? png.write(to: URL(fileURLWithPath: "\(iconsetDir)/\(filename)"))
}

print("Iconset created successfully!")
