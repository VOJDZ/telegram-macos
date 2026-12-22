// swift-tools-version:5.5
import Foundation
import PackageDescription
let package = Package(name: "render", platforms: [.macOS(.v10_13)],
    dependencies: [.package(name: "SwiftMath", path: ProcessInfo.processInfo.environment["SWIFTMATH"]!)],
    targets: [.executableTarget(name: "render", dependencies: ["SwiftMath"])])
