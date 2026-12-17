import EasyLog
import Testing

@Suite("Log")
struct LogTests {
    @Test
    func `should forward info without additional attributes`() {
        let sut = LogSpy()

        sut.info("Checkout started")

        #expect(sut.infoMessages == ["Checkout started"])
        #expect(sut.errorMessages.isEmpty)
    }

    @Test
    func `should forward errors without additional attributes`() {
        let sut = LogSpy()

        sut.error("Payment failed")

        #expect(sut.errorMessages == ["Payment failed"])
        #expect(sut.infoMessages.isEmpty)
    }
}

private final class LogSpy: Log {
    var infoMessages: [String] = []
    var errorMessages: [String] = []

    func setDefaultAttributes(_ attributes: [String: any Sendable]) {
        Issue.record("Unexpected configuration change")
    }

    func info(_ message: String, attributes: [String: Any]?) {
        #expect(attributes == nil)
        infoMessages.append(message)
    }

    func error(_ message: String, attributes: [String: Any]?) {
        #expect(attributes == nil)
        errorMessages.append(message)
    }
}
