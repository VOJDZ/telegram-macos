import AppKit
import SwiftMath

setvbuf(stdout, nil, _IOLBF, 0)
let corpus = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8).split(separator: "\n").map(String.init)

func pixels(_ formula: MTMathRenderedFormula) -> String {
    let width = Int(formula.size.width) * 2, height = Int(formula.size.height) * 2
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.scaleBy(x: 2, y: 2)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    formula.image.draw(in: CGRect(origin: .zero, size: formula.size))
    NSGraphicsContext.current = nil
    let bytes = UnsafeRawBufferPointer(start: context.data!, count: width * height * 4)
    var hash: UInt64 = 0xcbf29ce484222325, ink = 0
    for byte in bytes { hash = (hash ^ UInt64(byte)) &* 0x100000001b3; if byte != 0 { ink += 1 } }
    return "\(width)x\(height) ink=\(ink) \(String(hash, radix: 16))"
}

for (index, latex) in corpus.enumerated() {
    autoreleasepool {
        for (name, mode) in [("display", MTMathUILabelMode.display), ("text", .text)] {
            for authoring in [false, true] {
                let size: CGFloat = authoring ? 13 : 20
                let result = authoring ? MTMathRenderer.renderForAuthoring(latex: latex, fontSize: size, textColor: .red, mode: mode)
                                       : MTMathRenderer.render(latex: latex, fontSize: size, textColor: .black, mode: mode)
                let line = result.map { "\($0.width) \($0.ascent) \($0.descent) \(pixels($0))" } ?? "nil"
                print(index, name, authoring ? "authoring" : "render", line)
            }
        }
    }
}
