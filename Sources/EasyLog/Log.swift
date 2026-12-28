/// Records informational messages and errors with optional structured attributes.
///
/// Inject a logger into a feature so the app can choose the destination.
///
/// ```swift
/// func startCheckout(log: any Log) {
///     log.info("Checkout started", attributes: ["item_count": 2])
/// }
/// ```
///
/// Use nonempty messages and JSON-compatible values. Keep secrets and personal
/// data out of both messages and attributes. Delivery depends on the destination.
///
/// Conforming types must be `Sendable`, so a logger can be shared across
/// concurrency domains. Protect any mutable state they hold.
public protocol Log: Sendable {
    /// Replaces the attributes included with every subsequent record on this logger.
    ///
    /// Attributes supplied to `info` or `error` override matching keys for that
    /// record only. Use separate loggers for features with different defaults.
    ///
    /// - Parameter attributes: JSON-compatible, sendable values. Pass `[:]` to clear.
    ///
    /// ```swift
    /// log.setDefaultAttributes(["app": "Shop", "feature": "checkout"])
    /// log.info("Checkout started")
    /// ```
    func setDefaultAttributes(_ attributes: [String: any Sendable])

    /// Records an informational message.
    ///
    /// - Parameters:
    ///   - message: A description of what happened.
    ///   - attributes: Additional context for this record, or `nil`.
    func info(_ message: String, attributes: [String: Any]?)

    /// Records a failure without interrupting execution.
    ///
    /// - Parameters:
    ///   - message: A description of what failed.
    ///   - attributes: Additional context for this record, or `nil`.
    func error(_ message: String, attributes: [String: Any]?)
}

public extension Log {
    /// Records an informational message without additional attributes.
    func info(_ message: String) {
        info(message, attributes: nil)
    }

    /// Records a failure without additional attributes.
    func error(_ message: String) {
        error(message, attributes: nil)
    }
}
