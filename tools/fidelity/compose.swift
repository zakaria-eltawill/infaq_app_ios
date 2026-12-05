// Pairs web captures with iOS captures into side-by-side PNGs.
// usage: swift tools/fidelity/compose.swift <web-screens-dir> <ios-dir> <out-dir>
import AppKit

let args = CommandLine.arguments
guard args.count == 4 else { print("usage: compose.swift <web-screens-dir> <ios-dir> <out-dir>"); exit(1) }
let (webDir, iosDir, outDir) = (args[1], args[2], args[3])
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

/// iOS capture name → web capture folder.
let pairs: [(String, String)] = [
    ("login", "login"), ("join_token", "join_token"), ("register_token", "register_token"), ("reset_token", "reset_token"),
    ("onboarding", "onboarding"), ("charter", "charter"), ("complete-profile", "complete-profile"), ("home", "home"),
    ("cases", "cases"), ("cases_network", "cases_network"), ("cases_done", "cases_done"),
    ("cases_id", "cases_id_UNDER_REVIEW-FINANCIAL"), ("cases_id_edit", "cases_id_edit_UNDER_REVIEW-FINANCIAL"),
    ("cases_new", "cases_new"), ("ledger", "ledger"), ("me", "me"), ("notifications", "notifications"),
    ("guarantor", "guarantor"), ("committee", "committee"), ("committee_cases_id", "committee_cases_id_UNDER_REVIEW-FINANCIAL"),
]

func cg(_ path: String) -> CGImage? {
    guard let img = NSImage(contentsOfFile: path) else { return nil }
    return img.cgImage(forProposedRect: nil, context: nil, hints: nil)
}

let H: CGFloat = 1400, gap: CGFloat = 40, pad: CGFloat = 40, label: CGFloat = 70
var made = 0
for (ios, web) in pairs {
    guard let a = cg("\(webDir)/\(web)/light.png") ?? cg("\(webDir)/\(web)/light-invalid.png"), let b = cg("\(iosDir)/\(ios).png") else { print("skip \(ios)"); continue }
    let wa = CGFloat(a.width) * H / CGFloat(a.height), wb = CGFloat(b.width) * H / CGFloat(b.height)
    let size = CGSize(width: pad * 2 + wa + gap + wb, height: pad * 2 + label + H)
    guard let ctx = CGContext(data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { continue }
    ctx.setFillColor(NSColor(white: 0.93, alpha: 1).cgColor)
    ctx.fill(CGRect(origin: .zero, size: size))
    ctx.draw(a, in: CGRect(x: pad, y: pad, width: wa, height: H))
    ctx.draw(b, in: CGRect(x: pad + wa + gap, y: pad, width: wb, height: H))
    let g = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSGraphicsContext.current = g
    let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 30, weight: .semibold), .foregroundColor: NSColor.darkGray]
    NSString(string: "Web (live)").draw(at: CGPoint(x: pad, y: pad + H + 20), withAttributes: attrs)
    NSString(string: "iOS (mock data)").draw(at: CGPoint(x: pad + wa + gap, y: pad + H + 20), withAttributes: attrs)
    NSGraphicsContext.current = nil
    guard let out = ctx.makeImage() else { continue }
    let rep = NSBitmapImageRep(cgImage: out)
    try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(outDir)/\(ios).png"))
    made += 1
}
print("composed \(made) of \(pairs.count)")
