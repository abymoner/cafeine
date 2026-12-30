#!/usr/bin/env python3
"""Generate the app icon PNGs from the SF Symbol used in the menu bar.

The menu-bar item draws the SF Symbol `cup.and.saucer.fill` (see
CafeineApp.symbolImage). To keep the bundle icon identical to the menu-bar
icon, this script extracts that same symbol to PNGs at every required size.
Extraction is done by a small Swift helper compiled on the fly (swiftc is
always available with the Command Line Tools / Xcode).
"""
import os
import subprocess
import sys

SIZES = [16, 32, 64, 128, 256, 512, 1024]
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", ".build", "icon-assets")
SYMBOL = "cup.and.saucer.fill"

# Swift helper: renders the SF Symbol to a transparent PNG at a given size.
SWIFT_HELPER = r'''
import AppKit

let args = CommandLine.arguments
guard args.count == 4 else { exit(1) }
let name = args[1]
let size = Int(args[2])!
let out = args[3]

guard #available(macOS 11.0, *) else { exit(1) }
let config = NSImage.SymbolConfiguration(pointSize: CGFloat(size), weight: .regular)
guard let img = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
    .withSymbolConfiguration(config) else { exit(1) }

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
img.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
NSGraphicsContext.restoreGraphicsState()
let data = rep.representation(using: .png, properties: [:])!
try! data.write(to: URL(fileURLWithPath: out))
'''


def compile_helper(path):
    subprocess.run(["swiftc", "-o", path, "-"], input=SWIFT_HELPER, text=True, check=True)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    helper = os.path.join(OUT_DIR, "symbol_extract")
    compile_helper(helper)
    for s in SIZES:
        out = os.path.join(OUT_DIR, f"icon{s}.png")
        subprocess.run([helper, SYMBOL, str(s), out], check=True)
    os.remove(helper)
    print("wrote", ", ".join(f"icon{s}.png" for s in SIZES))


if __name__ == "__main__":
    main()
