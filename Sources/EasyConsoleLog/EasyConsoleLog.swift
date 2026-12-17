@_exported import EasyLog
internal import EasySharedLog
import Foundation
import OSLog

/// Writes private messages to Apple's unified logging system.
///
/// Attributes appear as compact, sorted JSON after the message. The logger
/// omits entries with values that cannot be represented as JSON.
///
/// ```swift
/// let log = EasyConsoleLog(subsystem: "com.example.shop", category: "Checkout")
/// log.setDefaultAttributes(["app": "Shop"])
/// log.info("Checkout started")
/// ```
public final class EasyConsoleLog: Log, Sendable {
    private let defaults = LogAttributesStore()
    private let write: @Sendable (OSLogType, String) -> Void

    /// Creates a logger that can be filtered in Console.
    ///
    /// - Parameters:
    ///   - subsystem: The app or subsystem identifier, typically a reverse DNS name.
    ///   - category: The component responsible for these records.
    public convenience init(subsystem: String, category: String) {
        let logger = Logger(subsystem: subsystem, category: category)
        self.init { level, text in
            logger.log(level: level, "\(text, privacy: .private)")
        }
    }

    init(write: @escaping @Sendable (OSLogType, String) -> Void) {
        self.write = write
    }

    /// Replaces this logger's defaults. Pass `[:]` to clear them.
    public func setDefaultAttributes(_ attributes: [String: any Sendable]) {
        defaults.replace(with: attributes)
    }

    /// Writes a private message at the information level.
    public func info(_ message: String, attributes: [String: Any]?) {
        write(.info, format(message, attributes: attributes))
    }

    /// Writes a private message at the error level.
    public func error(_ message: String, attributes: [String: Any]?) {
        write(.error, format(message, attributes: attributes))
    }

    private func format(_ message: String, attributes: [String: Any]?) -> String {
        guard let merged = defaults.merged(with: attributes), !merged.isEmpty else { return message }

        let valid = merged.filter { JSONSerialization.isValidJSONObject([$0.value]) }
        guard !valid.isEmpty,
              let data = try? JSONSerialization.data(withJSONObject: valid, options: [.sortedKeys]) else {
            return message
        }

        return "\(message) \(String(decoding: data, as: UTF8.self))"
    }
}
