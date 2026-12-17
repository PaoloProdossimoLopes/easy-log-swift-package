import Foundation

/// The lock protects all access to defaults. Each record merges its own snapshot.
package final class LogAttributesStore: @unchecked Sendable {
    private let lock = NSLock()
    private var defaults: [String: any Sendable] = [:]

    package init() {}

    package func replace(with attributes: [String: any Sendable]) {
        lock.withLock {
            defaults = attributes
        }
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
