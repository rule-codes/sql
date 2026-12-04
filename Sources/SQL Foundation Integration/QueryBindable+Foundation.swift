import Byte
public import Foundation
public import ISO_9075_Foundation
import RFC_4122
public import SQL
import Time

extension Date: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        let seconds = timeIntervalSince1970.rounded(.down)
        return .timestamp(
            Time.Instant(
                _unchecked: (),
                secondsSinceUnixEpoch: Int64(seconds),
                nanosecondFraction: Int32(((timeIntervalSince1970 - seconds) * 1_000_000_000).rounded(.down))
            )
        )
    }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let instant = try Time.Instant(decoder: &decoder)
        self.init(
            timeIntervalSince1970: Double(instant.secondsSinceUnixEpoch) + Double(instant.nanosecondFraction) / 1_000_000_000
        )
    }
}

extension UUID: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .uuid(IETF.RFC.`4122`.UUID(bytes: uuid)) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(uuid: try IETF.RFC.`4122`.UUID(decoder: &decoder).bytes)
    }
}

extension Data: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .blob(map(Byte.init(bitPattern:))) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(try [Byte](decoder: &decoder).map(\.bitPattern))
    }
}

extension URL: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .text(absoluteString) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let string = try String(decoder: &decoder)
        guard let url = Self(string: string) else { throw .dataCorrupted("\(string) as URL") }
        self = url
    }
}
