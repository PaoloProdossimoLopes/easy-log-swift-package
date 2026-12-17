import Foundation

/// The lock protects all access to defaults. Each record merges its own snapshot.
package final class LogAttributesStore: @unchecked Sendable {
    private let lock = NSLock()
    private var defaults: [String: any Sendable] = [:]

    package init() {}

    package func replace(with attributes: [String: any Sendable]) {
        // A released value can log from deinit. Release it after unlocking.
        var previous = attributes
        lock.withLock { swap(&defaults, &previous) }
        withExtendedLifetime(previous) {}
    }

    package func merged(with attributes: [String: Any]?) -> [String: Any]? {
        let snapshot = lock.withLock { defaults }
        guard !snapshot.isEmpty else { return attributes }

        var result: [String: Any] = snapshot
        if let attributes {
            result.merge(attributes) { _, explicit in explicit }
        }
        return result
    }
}
