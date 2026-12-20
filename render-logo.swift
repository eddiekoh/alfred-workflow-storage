import AppKit

// Render the storage icon at 512 px. Coordinates match logo.svg.
let size = 512
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
let flip = NSAffineTransform()
flip.translateX(by: 0, yBy: CGFloat(size))
flip.scaleX(by: 1, yBy: -1)
flip.concat()

func colour(_ hex: UInt32) -> NSColor {
    NSColor(deviceRed: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}
func ellipse(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> NSBezierPath {
    NSBezierPath(ovalIn: NSRect(x: x-rx, y: y-ry, width: rx*2, height: ry*2))
}
func gradient(_ path: NSBezierPath, _ start: UInt32, _ end: UInt32) {
    NSGradient(starting: colour(start), ending: colour(end))!.draw(in: path, angle: 45)
}
func stroke(_ path: NSBezierPath, _ hex: UInt32, _ width: CGFloat) {
    colour(hex).setStroke()
    path.lineWidth = width
    path.lineCapStyle = .round
    path.lineJoinStyle = .round
    path.stroke()
}
func point(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x, y: y) }
func disk(_ y: CGFloat) {
    let side = NSBezierPath()
    side.move(to: point(124, y))
    side.curve(to: point(256, y-50), controlPoint1: point(124, y-28), controlPoint2: point(183, y-50))
    side.curve(to: point(388, y), controlPoint1: point(329, y-50), controlPoint2: point(388, y-28))
    side.line(to: point(388, y+28))
    side.curve(to: point(256, y+79), controlPoint1: point(388, y+56), controlPoint2: point(329, y+79))
    side.curve(to: point(124, y+28), controlPoint1: point(183, y+79), controlPoint2: point(124, y+56))
    side.close()
    gradient(side, 0x526989, 0x263753)
    stroke(side, 0x7186A2, 2)
    let top = ellipse(256, y, 132, 50)
    gradient(top, 0x91A9C6, 0x516987)
    stroke(top, 0xA4B9D0, 2)
    let rim = NSBezierPath()
    rim.move(to: point(143, y+37))
    rim.curve(to: point(256, y+67), controlPoint1: point(164, y+55), controlPoint2: point(207, y+67))
    rim.curve(to: point(369, y+37), controlPoint1: point(305, y+67), controlPoint2: point(348, y+55))
    stroke(rim, 0x7190AF, 3)
}

let base = NSBezierPath(roundedRect: NSRect(x: 22, y: 22, width: 468, height: 468),
                        xRadius: 108, yRadius: 108)
gradient(base, 0x253653, 0x10182C)
let border = NSBezierPath(roundedRect: NSRect(x: 23, y: 23, width: 466, height: 466),
                          xRadius: 107, yRadius: 107)
stroke(border, 0x536783, 2)
colour(0x151F34).setFill()
ellipse(256, 391, 148, 24).fill()
disk(298)
disk(236)
disk(174)
colour(0x304761).setFill()
ellipse(256, 174, 93, 32).fill()
stroke(ellipse(256, 174, 83, 27), 0x536B85, 15)
let arc = NSBezierPath()
for step in 0...160 {
    let angle = -CGFloat.pi/2 + CGFloat(step)/160 * CGFloat.pi * 1.42
    let p = point(256 + 83*cos(angle), 174 + 27*sin(angle))
    if step == 0 { arc.move(to: p) } else { arc.line(to: p) }
}
stroke(arc, 0x70E8D0, 15)
for y: CGFloat in [231, 293, 355] {
    colour(0x77EBD5).setFill()
    ellipse(354, y, 5, 5).fill()
}
NSGraphicsContext.restoreGraphicsState()
let destination = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "icon.png")
try bitmap.representation(using: .png, properties: [:])!.write(to: destination)
