@_exported import EasyLog
internal import EasySharedLog
import PostHog

/// Sends structured records to PostHog Logs using the app's shared SDK.
///
/// Configure the SDK once at app startup. The SDK handles consent, local
/// persistence and delivery. It can discard records, including blank messages.
/// Pass only JSON-compatible attributes that are safe to send to PostHog.
///
/// ```swift
/// let log = EasyPostHogLog()
/// log.setDefaultAttributes(["app": "Shop"])
/// log.error("Payment failed", attributes: ["code": 402])
/// ```
public final class EasyPostHogLog: Log, Sendable {
    private let defaults = LogAttributesStore()
    private let capture: @Sendable (String, PostHogLogSeverity, [String: Any]?) -> Void

    /// Uses the shared PostHog instance without changing its configuration.
    public convenience init() {
        self.init { message, level, attributes in
            PostHogSDK.shared.captureLog(message, level: level, attributes: attributes)
        }
    }

    init(capture: @escaping @Sendable (String, PostHogLogSeverity, [String: Any]?) -> Void) {
        self.capture = capture
    }

    /// Replaces this logger's defaults. Pass `[:]` to clear them.
    public func setDefaultAttributes(_ attributes: [String: any Sendable]) {
        defaults.replace(with: attributes)
    }

    /// Captures an informational record with structured attributes.
    public func info(_ message: String, attributes: [String: Any]?) {
        capture(message, .info, defaults.merged(with: attributes))
    }

    /// Captures an error record with structured attributes.
    public func error(_ message: String, attributes: [String: Any]?) {
        capture(message, .error, defaults.merged(with: attributes))
    }
}
