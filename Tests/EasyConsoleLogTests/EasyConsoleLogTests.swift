@testable import EasyConsoleLog
import EasyMock
import OSLog
import Testing

@Suite("EasyConsoleLog")
struct EasyConsoleLogTests {
    @Test
    func `should log info once with the configured defaults`() {
        let (sut, write) = makeSut()

        sut.setDefaultAttributes(["app": "Shop"])
        sut.info("Started")

        #expect(write.spies == [Entry(level: .info, text: #"Started {"app":"Shop"}"#)])
    }

    @Test
    func `should log errors with sorted JSON and per-record overrides`() {
        let (sut, write) = makeSut()

        sut.setDefaultAttributes(["feature": "checkout", "app": "Shop"])
        sut.error("Failed", attributes: ["retryable": true, "feature": "payment", "code": 402])

        let text = #"Failed {"app":"Shop","code":402,"feature":"payment","retryable":true}"#
        #expect(write.spies == [Entry(level: .error, text: text)])
    }

    @Test
    func `should preserve valid attributes when an entry cannot be serialized`() {
        let (sut, write) = makeSut()

        sut.setDefaultAttributes(["app": "Shop"])
        sut.info("Started", attributes: ["items": [1, 2], "invalid": Double.nan])

        #expect(write.spies == [Entry(level: .info, text: #"Started {"app":"Shop","items":[1,2]}"#)])
    }

    @Test
    func `should omit the suffix when there are no valid attributes`() {
        let (sut, write) = makeSut()

        sut.setDefaultAttributes(["app": "Shop"])
        sut.setDefaultAttributes([:])
        sut.info("Started")
        sut.info("Started", attributes: [:])
        sut.info("Started", attributes: ["invalid": Double.infinity])

        #expect(write.spies == Array(repeating: Entry(level: .info, text: "Started"), count: 3))
    }

    private struct Entry: Equatable, Sendable {
        let level: OSLogType
        let text: String
    }

    private func makeSut() -> (sut: any Log, write: Mock<Entry, Void>) {
        let write = Mock<Entry, Void>()
        let sut = EasyConsoleLog { level, text in
            write.synchronize(Entry(level: level, text: text))
        }
        return (sut, write)
    }
}
