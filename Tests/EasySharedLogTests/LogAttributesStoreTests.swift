import Dispatch
import EasyMock
import EasySharedLog
import Testing

@Suite("LogAttributesStore")
struct LogAttributesStoreTests {
    @Test
    func `should preserve the original attributes when there are no defaults`() {
        let sut = LogAttributesStore()

        #expect(sut.merged(with: nil) == nil)
        #expect(sut.merged(with: [:])?.isEmpty == true)
        #expect(sut.merged(with: ["count": 2])?["count"] as? Int == 2)
    }

    @Test
    func `should override defaults for one record only`() {
        let sut = LogAttributesStore()
        sut.replace(with: ["app": "Shop", "feature": "checkout"])

        let record = sut.merged(with: ["feature": "payment", "retryable": true])

        #expect(record?["app"] as? String == "Shop")
        #expect(record?["feature"] as? String == "payment")
        #expect(record?["retryable"] as? Bool == true)
        #expect(sut.merged(with: nil) as? [String: String] == ["app": "Shop", "feature": "checkout"])
    }

    @Test
    func `should replace and clear defaults independently for each instance`() {
        let sut = LogAttributesStore()
        let other = LogAttributesStore()
        sut.replace(with: ["app": "Shop"])
        other.replace(with: ["app": "Inventory"])

        sut.replace(with: ["feature": "checkout"])

        #expect(sut.merged(with: [:]) as? [String: String] == ["feature": "checkout"])

        sut.replace(with: [:])

        #expect(sut.merged(with: nil) == nil)
        #expect(other.merged(with: nil) as? [String: String] == ["app": "Inventory"])
    }

    @Test
    func `should allow a released attribute to read the new defaults`() {
        let sut = LogAttributesStore()
        let onRelease = Mock<[String: String]?, Void>()
        sut.replace(with: ["value": AttributeOnRelease {
            onRelease.synchronize(sut.merged(with: nil) as? [String: String])
        }])

        sut.replace(with: ["app": "Shop"])

        #expect(onRelease.spies == [["app": "Shop"]])
    }

    @Test
    func `should read complete snapshots during concurrent replacements`() {
        let sut = LogAttributesStore()

        DispatchQueue.concurrentPerform(iterations: 500) { index in
            sut.replace(with: ["first": index, "second": index])

            let record = sut.merged(with: ["index": index]) as? [String: Int]

            #expect(record?["first"] != nil)
            #expect(record?["first"] == record?["second"])
            #expect(record?["index"] == index)
        }
    }
}

private final class AttributeOnRelease: Sendable {
    let onRelease: @Sendable () -> Void

    init(onRelease: @escaping @Sendable () -> Void) {
        self.onRelease = onRelease
    }

    deinit {
        onRelease()
    }
}
