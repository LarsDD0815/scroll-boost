// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

// Generates the app icon: two offset fingers whose motion fades into stripes.
// Usage: swift make-icon.swift output.png
import AppKit

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ hex: Int) -> CGColor {
    CGColor(colorSpace: space, components: [CGFloat(hex >> 16 & 255) / 255, CGFloat(hex >> 8 & 255) / 255,
                                            CGFloat(hex & 255) / 255, 1])!
}
let vermilion = color(0xFF4A1C), ink = color(0x131316), cream = color(0xF5F0E6)

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

func rounded(_ r: CGRect, _ radius: CGFloat) -> CGPath {
    CGPath(roundedRect: r, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

// 824 pt tile, centered on 1024.
ctx.translateBy(x: 100, y: 100)
let tile = rounded(CGRect(x: 0, y: 0, width: 824, height: 824), 186)
ctx.addPath(tile); ctx.setFillColor(ink); ctx.fillPath()
ctx.addPath(tile); ctx.clip()

func finger(_ x: CGFloat, _ tip: CGFloat, _ c: CGColor) {
    let w: CGFloat = 176
    ctx.saveGState()
    ctx.addPath(rounded(CGRect(x: x, y: tip, width: w, height: 900), w / 2)); ctx.clip()
    ctx.setFillColor(c)
    ctx.fill(CGRect(x: x, y: tip, width: w, height: 250))
    var y = tip + 282
    for h in [74, 46, 24, 10] as [CGFloat] {
        ctx.fill(CGRect(x: x, y: y, width: w, height: h)); y += h + 32
    }
    ctx.restoreGState()
}
finger(218, 210, cream)
finger(430, 122, vermilion)

try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
