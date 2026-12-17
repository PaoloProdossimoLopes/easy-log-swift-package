@testable import EasyConsoleLog
import OSLog
import Testing

@Suite("EasyConsoleLog")
struct EasyConsoleLogTests {
    @Test
    func `should log info once with the configured defaults`() async {
        await confirmation { written in
            let sut: any Log = EasyConsoleLog { level, text in
                #expect(level == .info)
                #expect(text == #"Started {"app":"Shop"}"#)
                written()
            }

            sut.setDefaultAttributes(["app": "Shop"])
            sut.info("Started")
        }
    }

    @Test
    func `should log errors with sorted JSON and per-record overrides`() async {
        await confirmation { written in
            let sut = EasyConsoleLog { level, text in
                #expect(level == .error)
                #expect(text == #"Failed {"app":"Shop","code":402,"feature":"payment","retryable":true}"#)
                written()
            }

            sut.setDefaultAttributes(["feature": "checkout", "app": "Shop"])
            sut.error("Failed", attributes: ["retryable": true, "feature": "payment", "code": 402])
        }
    }

    @Test
    func `should preserve valid attributes when an entry cannot be serialized`() async {
        await confirmation { written in
            let sut = EasyConsoleLog { _, text in
                #expect(text == #"Started {"app":"Shop","items":[1,2]}"#)
                written()
            }

            sut.setDefaultAttributes(["app": "Shop"])
            sut.info("Started", attributes: ["items": [1, 2], "invalid": Double.nan])
        }
    }

    @Test
    func `should omit the suffix when there are no valid attributes`() async {
        await confirmation(expectedCount: 3) { written in
            let sut = EasyConsoleLog { _, text in
                #expect(text == "Started")
                written()
            }

            sut.setDefaultAttributes(["app": "Shop"])
            sut.setDefaultAttributes([:])
            sut.info("Started")
            sut.info("Started", attributes: [:])
            sut.info("Started", attributes: ["invalid": Double.infinity])
        }
    }
}
