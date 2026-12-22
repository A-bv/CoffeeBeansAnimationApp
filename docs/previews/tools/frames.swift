// usage: swift frames.swift in.mov outDir fps start duration width
import AVFoundation
import AppKit
let a = CommandLine.arguments
let asset = AVURLAsset(url: URL(fileURLWithPath: a[1]))
let out = URL(fileURLWithPath: a[2])
let fps = Double(a[3])!, start = Double(a[4])!, dur = Double(a[5])!, width = Double(a[6])!
try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
let gen = AVAssetImageGenerator(asset: asset)
gen.appliesPreferredTrackTransform = true
gen.requestedTimeToleranceBefore = .zero
gen.requestedTimeToleranceAfter = .zero
gen.maximumSize = CGSize(width: width, height: 10000)
let n = Int(dur * fps)
for i in 0..<n {
    let t = CMTime(seconds: start + Double(i) / fps, preferredTimescale: 600)
    let cg = try gen.copyCGImage(at: t, actualTime: nil)
    let rep = NSBitmapImageRep(cgImage: cg)
    let data = rep.representation(using: .png, properties: [:])!
    try data.write(to: out.appendingPathComponent(String(format: "f%04d.png", i)))
}
print("wrote", n)
