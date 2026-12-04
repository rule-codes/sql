public import Foundation
public import ISO_9075_Foundation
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
