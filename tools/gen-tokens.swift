#!/usr/bin/env swift
//
//  gen-tokens.swift
//  Teela
//
//  Reads shared/tokens.json and writes the per-platform token outputs.
//
//    swift tools/gen-tokens.swift            # report only, writes nothing
//    swift tools/gen-tokens.swift --write     # apply
//
//  Run it by hand from the repo root and commit what it produces. There is no build
//  phase and no CI step on purpose: the whole point is that generated files stay
//  readable in review, and that regenerating is a decision rather than a side effect.
//
//  This owns hex values and numbers. It does NOT own the accessor layer —
//  Color+System.swift keeps its names, its grouping, and its contrast notes by hand.
//  If you find yourself wanting to generate those too, stop: the comments are the part
//  that matters, and a generator would delete them.
//

import Foundation

// MARK: - Plumbing

let args = CommandLine.arguments
let shouldWrite = args.contains("--write")

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let tokensURL = root.appendingPathComponent("shared/tokens.json")
let xcassetsURL = root.appendingPathComponent(
    "apple/TeelaKit/Sources/TeelaDesignSystem/Resources/Colors.xcassets"
)

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    exit(1)
}

guard FileManager.default.fileExists(atPath: tokensURL.path) else {
    fail("no shared/tokens.json — run this from the repo root")
}
guard FileManager.default.fileExists(atPath: xcassetsURL.path) else {
    fail("no Colors.xcassets at \(xcassetsURL.path)")
}

let raw = try Data(contentsOf: tokensURL)
guard let json = try JSONSerialization.jsonObject(with: raw) as? [String: Any],
      let colors = json["color"] as? [String: Any]
else {
    fail("tokens.json is not shaped as expected — needs a top-level \"color\" object")
}

// MARK: - Colour parsing

struct Swatch {
    let name: String        // token key, e.g. "mint500"
    let asset: String       // .colorset name
    let light: String       // "#rrggbb"
    let dark: String
    let conflict: (shipped: String, winner: String)?
}

/// "#89d7b7" -> ("0x89", "0xD7", "0xB7"). Xcode writes uppercase hex components.
func components(_ hex: String) -> (r: String, g: String, b: String) {
    var s = hex.trimmingCharacters(in: .whitespaces)
    if s.hasPrefix("#") { s.removeFirst() }
    guard s.count == 6, let v = UInt32(s, radix: 16) else { fail("bad hex: \(hex)") }
    let byte = { (shift: UInt32) in String(format: "0x%02X", (v >> shift) & 0xFF) }
    return (byte(16), byte(8), byte(0))
}

var swatches: [Swatch] = []
for (key, value) in colors {
    if key.hasPrefix("_") { continue }          // "_note" and friends
    guard let entry = value as? [String: Any] else { continue }
    guard let asset = entry["ios"] as? String,
          let light = entry["light"] as? String,
          let dark = entry["dark"] as? String
    else { fail("colour \"\(key)\" is missing ios/light/dark") }

    var conflict: (String, String)?
    if let c = entry["conflict"] as? [String: Any],
       let shipped = c["shipped"] as? String,
       let winner = c["winner"] as? String {
        conflict = (shipped, winner)
    }
    swatches.append(Swatch(name: key, asset: asset, light: light, dark: dark,
                           conflict: conflict))
}
swatches.sort { $0.name < $1.name }

// MARK: - Emit

/// Matches Xcode's own formatting byte for byte, so regenerating an unchanged token
/// produces an empty diff rather than a whitespace one.
func colorsetJSON(light: String, dark: String) -> String {
    let l = components(light)
    let d = components(dark)
    func block(_ c: (r: String, g: String, b: String), appearance: String?) -> String {
        let head = appearance.map {
            """
                  "appearances" : [
                    {
                      "appearance" : "luminosity",
                      "value" : "\($0)"
                    }
                  ],

            """
        } ?? ""
        return """
            {
        \(head.isEmpty ? "" : head)      "color" : {
                "color-space" : "srgb",
                "components" : {
                  "alpha" : "1.000",
                  "blue" : "\(c.b)",
                  "green" : "\(c.g)",
                  "red" : "\(c.r)"
                }
              },
              "idiom" : "universal"
            }
        """
    }
    return """
    {
      "colors" : [
        \(block(l, appearance: nil).trimmingCharacters(in: .whitespaces)),
        \(block(d, appearance: "dark").trimmingCharacters(in: .whitespaces))
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }

    """
}

var changed: [String] = []
var created: [String] = []
var conflicts: [String] = []

for s in swatches {
    let dir = xcassetsURL.appendingPathComponent("\(s.asset).colorset")
    let file = dir.appendingPathComponent("Contents.json")
    let next = colorsetJSON(light: s.light, dark: s.dark)
    let current = try? String(contentsOf: file, encoding: .utf8)

    if let c = s.conflict {
        conflicts.append("  \(s.name): shipped \(c.shipped) vs tokens.json \(s.light) — \(c.winner) wins")
    }

    if current == nil {
        created.append("  \(s.asset).colorset  \(s.light) / \(s.dark)")
    } else if current != next {
        changed.append("  \(s.asset).colorset  → \(s.light) / \(s.dark)")
    }

    guard shouldWrite else { continue }
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    try next.write(to: file, atomically: true, encoding: .utf8)
}

// Assets in the catalog that tokens.json doesn't know about. Not an error — flag them,
// because an orphan is how the two sides drifted apart last time.
let declared = Set(swatches.map { "\($0.asset).colorset" })
let onDisk = (try? FileManager.default.contentsOfDirectory(atPath: xcassetsURL.path)) ?? []
let orphans = onDisk.filter { $0.hasSuffix(".colorset") && !declared.contains($0) }.sorted()

// MARK: - Report

print("tokens.json → Colors.xcassets   (\(swatches.count) colours)")

if !conflicts.isEmpty {
    print("\nconflicts recorded in tokens.json:")
    conflicts.forEach { print($0) }
}
if !created.isEmpty {
    print("\nnew:")
    created.forEach { print($0) }
}
if !changed.isEmpty {
    print("\nchanged:")
    changed.forEach { print($0) }
}
if !orphans.isEmpty {
    print("\norphaned in the catalog, absent from tokens.json:")
    orphans.forEach { print("  \($0)") }
}
if created.isEmpty && changed.isEmpty {
    print("\nup to date.")
} else if shouldWrite {
    print("\nwritten. `git diff` the catalog, then build before committing.")
} else {
    print("\nnothing written. re-run with --write to apply.")
}

// TODO: Compose output. Emits `android/.../ui/theme/Tokens.kt` — a light and a dark
// ColorScheme plus the spacing and layout values, with `layout.minTapTarget` reading its
// "android" override rather than the iOS number. Deferred until android/ has a module and
// therefore a package path to write into.
