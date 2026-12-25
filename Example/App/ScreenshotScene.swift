import Foundation

/// Scenes that CI captures for the README, opened with `-screenshot <scene>`. The transitions are held still at
/// ``progress``, so every capture shows the same moment. Normal launches are not affected.
enum ScreenshotScene: String {
    case effects
    case card

    static let progress = 0.45

    static var current: ScreenshotScene? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-screenshot"), arguments.indices.contains(index + 1) else { return nil }
        return ScreenshotScene(rawValue: arguments[index + 1])
    }

    /// Tells scripts/screenshots.sh that the scene is on screen.
    func report() async {
        try? await Task.sleep(for: .seconds(2))
        let marker = URL(filePath: NSTemporaryDirectory()).appending(path: "screenshot-ready")
        try? rawValue.write(to: marker, atomically: true, encoding: .utf8)
    }
}
