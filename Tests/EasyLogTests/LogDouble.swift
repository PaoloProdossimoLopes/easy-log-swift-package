import EasyLog
import EasyMock

// Records carry `Any` attributes, but every mock guards its state with a lock.
struct LogDouble: Log, @unchecked Sendable {
    typealias Record = (message: String, attributes: [String: Any]?)

    let setDefaultAttributesMock = Mock<[String: any Sendable], Void>()
    let infoMock = Mock<Record, Void>()
    let errorMock = Mock<Record, Void>()

    func setDefaultAttributes(_ attributes: [String: any Sendable]) {
        setDefaultAttributesMock.synchronize(attributes)
    }

    func info(_ message: String, attributes: [String: Any]?) {
        infoMock.synchronize((message, attributes))
    }

    func error(_ message: String, attributes: [String: Any]?) {
        errorMock.synchronize((message, attributes))
    }
}
