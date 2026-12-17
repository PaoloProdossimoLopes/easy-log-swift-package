import EasyLog
import Testing

@Suite("Log")
struct LogTests {
    @Test
    func `should forward info without additional attributes`() {
        let sut = LogDouble()

        sut.info("Checkout started")

        #expect(sut.infoMock.spies.map(\.message) == ["Checkout started"])
        #expect(sut.infoMock.spies.first?.attributes == nil)
        #expect(!sut.errorMock.wasCalled)
        #expect(!sut.setDefaultAttributesMock.wasCalled)
    }

    @Test
    func `should forward errors without additional attributes`() {
        let sut = LogDouble()

        sut.error("Payment failed")

        #expect(sut.errorMock.spies.map(\.message) == ["Payment failed"])
        #expect(sut.errorMock.spies.first?.attributes == nil)
        #expect(!sut.infoMock.wasCalled)
        #expect(!sut.setDefaultAttributesMock.wasCalled)
    }
}
