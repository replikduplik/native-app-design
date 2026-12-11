// Template: render SwiftUI components to PNG in light/dark and at large text sizes.
// Copy into the app's test target (e.g. AppTests/DesignSnapshots.swift), replace the
// `cases` with real components and sample data, then run on the user's Mac:
//
//   xcodebuild test -scheme <Scheme> -destination 'platform=macOS' \
//     -only-testing:<TestTarget>/DesignSnapshots
//   (for iOS: -destination 'platform=iOS Simulator,name=iPhone 16 Pro')
//
// PNGs land in $SNAPSHOT_DIR (default /tmp/design-snapshots). ImageRenderer draws pure
// SwiftUI well; platform-backed views (List, Table, TextField, Map, WebView) can come out
// blank or as placeholders — capture whole screens with mac_capture.sh instead.

import SwiftUI
import Testing
#if canImport(AppKit)
import AppKit
#else
import UIKit
#endif

@testable import MyApp  // <- the app module

@MainActor
struct DesignSnapshots {
    // name -> view. Use realistic data: long Turkish names, large amounts, empty states.
    let cases: [(String, AnyView)] = [
        ("primary-button", AnyView(Text("Replace with component").padding())),
    ]

    let sizes: [(String, DynamicTypeSize)] = [("m", .medium), ("xxxl", .xxxLarge), ("ax3", .accessibility3)]

    @Test func renderAll() throws {
        let dir = URL(fileURLWithPath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] ?? "/tmp/design-snapshots")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        for (name, view) in cases {
            for scheme in [ColorScheme.light, .dark] {
                for (sizeName, size) in sizes {
                    let content = view
                        .padding(24)
                        .background(Color(white: scheme == .dark ? 0.08 : 0.96))
                        .environment(\.colorScheme, scheme)
                        .environment(\.dynamicTypeSize, size)
                        .environment(\.locale, Locale(identifier: "tr_TR"))
                        .frame(width: 420)
                        .fixedSize(horizontal: false, vertical: true)
                    let renderer = ImageRenderer(content: content)
                    renderer.scale = 2
                    let file = dir.appendingPathComponent("\(name)-\(scheme == .dark ? "dark" : "light")-\(sizeName).png")
                    try png(renderer).write(to: file)
                }
            }
        }
    }

    private func png(_ r: ImageRenderer<some View>) throws -> Data {
        #if canImport(AppKit)
        guard let cg = r.cgImage else { throw CocoaError(.fileWriteUnknown) }
        return NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])!
        #else
        guard let data = r.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
        return data
        #endif
    }
}

// Motion can't be captured by ImageRenderer. For buttons/transitions either:
//  - record the running app: mac_capture.sh ios-rec / mac-rec, then contact_sheet.py --video
//  - or drive the interaction automatically with an XCUITest while recording
//    (app.buttons["Save"].press(forDuration: 0.3)), so the clip is repeatable.
