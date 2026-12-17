@testable import EasyPostHogLog
import Testing

@Suite("EasyPostHogLog")
struct EasyPostHogLogTests {
    @Test
    func `should capture info once with the configured defaults`() async {
        await confirmation { captured in
            let sut: any Log = EasyPostHogLog { message, level, attributes in
                #expect(message == "Started")
                #expect(level == .info)
                #expect(attributes as? [String: String] == ["app": "Shop"])
                captured()
            }

            sut.setDefaultAttributes(["app": "Shop"])
            sut.info("Started")
        }
    }

    @Test
    func `should capture errors with structured attributes and per-record overrides`() async {
        await confirmation { captured in
            let sut = EasyPostHogLog { message, level, attributes in
                #expect(message == "Failed")
                #expect(level == .error)
                #expect(attributes?["app"] as? String == "Shop")
                #expect(attributes?["feature"] as? String == "payment")
                #expect(attributes?["code"] as? Int == 402)
                #expect(attributes?["retryable"] as? Bool == true)
                #expect(attributes?["items"] as? [String] == ["book", "pen"])
                captured()
            }

            sut.setDefaultAttributes(["app": "Shop", "feature": "checkout"])
            sut.error("Failed", attributes: [
                "feature": "payment", "code": 402, "retryable": true, "items": ["book", "pen"]
            ])
        }
    }

    @Test
    func `should pass nil when defaults are cleared and no attributes are given`() async {
        await confirmation { captured in
            let sut = EasyPostHogLog { message, level, attributes in
                #expect(message == "Failed")
                #expect(level == .error)
                #expect(attributes == nil)
                captured()
            }

            sut.setDefaultAttributes(["app": "Shop"])
            sut.setDefaultAttributes([:])
            sut.error("Failed")
        }
    }

    @Test
    func `should keep separate defaults for different features`() async {
        await confirmation(expectedCount: 2) { captured in
            let checkout = EasyPostHogLog { _, _, attributes in
                #expect(attributes as? [String: String] == ["feature": "checkout"])
                captured()
            }
            let search = EasyPostHogLog { _, _, attributes in
                #expect(attributes as? [String: String] == ["feature": "search"])
                captured()
            }

            checkout.setDefaultAttributes(["feature": "checkout"])
            search.setDefaultAttributes(["feature": "search"])
            checkout.info("Started")
            search.info("Started")
        }
    }
}
