@testable import EasyPostHogLog
import EasyMock
import Testing

@Suite("EasyPostHogLog")
struct EasyPostHogLogTests {
    @Test
    func `should capture info once with the configured defaults`() {
        let capture = Mock<String, Void>()
        let sut: any Log = EasyPostHogLog { message, level, attributes in
            capture.synchronize(message)
            #expect(level == .info)
            #expect(attributes as? [String: String] == ["app": "Shop"])
        }

        sut.setDefaultAttributes(["app": "Shop"])
        sut.info("Started")

        #expect(capture.spies == ["Started"])
    }

    @Test
    func `should capture errors with structured attributes and per-record overrides`() {
        let capture = Mock<String, Void>()
        let sut = EasyPostHogLog { message, level, attributes in
            capture.synchronize(message)
            #expect(level == .error)
            #expect(attributes?["app"] as? String == "Shop")
            #expect(attributes?["feature"] as? String == "payment")
            #expect(attributes?["code"] as? Int == 402)
            #expect(attributes?["retryable"] as? Bool == true)
            #expect(attributes?["items"] as? [String] == ["book", "pen"])
        }

        sut.setDefaultAttributes(["app": "Shop", "feature": "checkout"])
        sut.error("Failed", attributes: [
            "feature": "payment", "code": 402, "retryable": true, "items": ["book", "pen"]
        ])

        #expect(capture.spies == ["Failed"])
    }

    @Test
    func `should pass nil when defaults are cleared and no attributes are given`() {
        let capture = Mock<String, Void>()
        let sut = EasyPostHogLog { message, level, attributes in
            capture.synchronize(message)
            #expect(level == .error)
            #expect(attributes == nil)
        }

        sut.setDefaultAttributes(["app": "Shop"])
        sut.setDefaultAttributes([:])
        sut.error("Failed")

        #expect(capture.spies == ["Failed"])
    }

    @Test
    func `should keep separate defaults for different features`() {
        let checkoutCapture = Mock<[String: String]?, Void>()
        let searchCapture = Mock<[String: String]?, Void>()
        let checkout = EasyPostHogLog { _, _, attributes in
            checkoutCapture.synchronize(attributes as? [String: String])
        }
        let search = EasyPostHogLog { _, _, attributes in
            searchCapture.synchronize(attributes as? [String: String])
        }

        checkout.setDefaultAttributes(["feature": "checkout"])
        search.setDefaultAttributes(["feature": "search"])
        checkout.info("Started")
        search.info("Started")

        #expect(checkoutCapture.spies == [["feature": "checkout"]])
        #expect(searchCapture.spies == [["feature": "search"]])
    }
}
