// Draws the Share VPN app icon (1024x1024 PNG) with Core Graphics.
// Usage: swiftc make-icon.swift -o make-icon && ./make-icon out.png
import AppKit

let size: CGFloat = 1024
let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
let nsctx = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = nsctx
let cg = nsctx.cgContext
let space = CGColorSpaceCreateDeviceRGB()

func color(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [
        CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255, a])!
}
func linear(_ stops: [(CGFloat, CGColor)]) -> CGGradient {
    CGGradient(colorsSpace: space, colors: stops.map { $0.1 } as CFArray, locations: stops.map { $0.0 })!
}

// --- Squircle (macOS icon grid: 824pt artwork centred in 1024pt) -------------
let art = CGRect(x: 100, y: 100, width: 824, height: 824)
let squircle = CGPath(roundedRect: art, cornerWidth: 190, cornerHeight: 190, transform: nil)

cg.saveGState()
cg.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: color(0x000000, 0.45))
cg.addPath(squircle); cg.setFillColor(color(0x1B1553)); cg.fillPath()
cg.restoreGState()

cg.saveGState()
cg.addPath(squircle); cg.clip()

// Background: deep indigo to electric violet
cg.drawLinearGradient(linear([(0, color(0x0E0B3A)), (0.55, color(0x2A1C86)), (1, color(0x5B3DF0))]),
                      start: CGPoint(x: 200, y: 100), end: CGPoint(x: 800, y: 924), options: [])

// Cyan glow behind the shield
cg.drawRadialGradient(linear([(0, color(0x22D3EE, 0.55)), (0.55, color(0x22D3EE, 0.12)), (1, color(0x22D3EE, 0))]),
                      startCenter: CGPoint(x: 512, y: 470), startRadius: 0,
                      endCenter: CGPoint(x: 512, y: 470), endRadius: 460, options: [])

// Soft top highlight
cg.drawLinearGradient(linear([(0, color(0xFFFFFF, 0.16)), (1, color(0xFFFFFF, 0))]),
                      start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 560), options: [])

// --- Sharing arcs (broadcast from the shield) --------------------------------
let arcCenter = CGPoint(x: 512, y: 612)
let arcs: [(CGFloat, CGFloat)] = [(95, 1.0), (170, 0.86), (245, 0.68)]
cg.setLineCap(.round)
cg.setLineWidth(40)
for (r, a) in arcs {
    cg.saveGState()
    cg.setShadow(offset: .zero, blur: 28, color: color(0x22D3EE, 0.8 * a))
    cg.setStrokeColor(color(0x67E8F9, a))
    cg.addArc(center: arcCenter, radius: r, startAngle: 38 * .pi / 180, endAngle: 142 * .pi / 180, clockwise: false)
    cg.strokePath()
    cg.restoreGState()
}

// --- Shield -------------------------------------------------------------------
let cx: CGFloat = 512, top: CGFloat = 604, h: CGFloat = 400, w: CGFloat = 330
let bottom = top - h
func p(_ dx: CGFloat, _ dyFrac: CGFloat) -> CGPoint { CGPoint(x: cx + dx, y: top - dyFrac * h) }
let shield = CGMutablePath()
shield.move(to: p(0, 0))
shield.addCurve(to: p(w / 2, 0.13), control1: p(w * 0.20, 0.07), control2: p(w * 0.38, 0.11))
shield.addLine(to: p(w / 2, 0.46))
shield.addCurve(to: CGPoint(x: cx, y: bottom), control1: p(w / 2, 0.76), control2: CGPoint(x: cx + w * 0.22, y: bottom + 0.12 * h))
shield.addCurve(to: p(-w / 2, 0.46), control1: CGPoint(x: cx - w * 0.22, y: bottom + 0.12 * h), control2: p(-w / 2, 0.76))
shield.addLine(to: p(-w / 2, 0.13))
shield.addCurve(to: p(0, 0), control1: p(-w * 0.38, 0.11), control2: p(-w * 0.20, 0.07))
shield.closeSubpath()

cg.saveGState()
cg.setShadow(offset: CGSize(width: 0, height: -16), blur: 36, color: color(0x05031F, 0.6))
cg.addPath(shield); cg.setFillColor(color(0xFFFFFF)); cg.fillPath()
cg.restoreGState()

cg.saveGState()
cg.addPath(shield); cg.clip()
cg.drawLinearGradient(linear([(0, color(0xFFFFFF)), (0.6, color(0xDDF4FF)), (1, color(0x9ADCF7))]),
                      start: CGPoint(x: cx, y: top), end: CGPoint(x: cx, y: bottom), options: [])
// inner bevel line
cg.restoreGState()
cg.saveGState()
cg.addPath(shield)
cg.setStrokeColor(color(0xFFFFFF, 0.9)); cg.setLineWidth(6); cg.strokePath()
cg.restoreGState()

// --- Keyhole ------------------------------------------------------------------
let keyColor = color(0x2A1C86)
let kc = CGPoint(x: cx, y: top - 0.40 * h)
cg.setFillColor(keyColor)
cg.fillEllipse(in: CGRect(x: kc.x - 42, y: kc.y - 42, width: 84, height: 84))
let slot = CGMutablePath()
slot.move(to: CGPoint(x: kc.x - 20, y: kc.y - 28))
slot.addLine(to: CGPoint(x: kc.x + 20, y: kc.y - 28))
slot.addLine(to: CGPoint(x: kc.x + 32, y: kc.y - 118))
slot.addLine(to: CGPoint(x: kc.x - 32, y: kc.y - 118))
slot.closeSubpath()
cg.addPath(slot); cg.fillPath()

cg.restoreGState()   // squircle clip

// Thin rim light on the squircle edge
cg.saveGState()
cg.addPath(squircle)
cg.setStrokeColor(color(0xFFFFFF, 0.18)); cg.setLineWidth(3); cg.strokePath()
cg.restoreGState()

NSGraphicsContext.restoreGraphicsState()
let png = rep.representation(using: .png, properties: [:])!
try! png.write(to: URL(fileURLWithPath: outPath))
print("wrote \(outPath)")
