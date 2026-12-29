public import Foundation
public import ISO_9075_2
public import SQL
import Time

extension Date: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value {
        let floored = timeIntervalSince1970.rounded(.down)
        do throws(Time.Instant.Error) {
            guard
                let seconds = Int64(exactly: floored),
                let nanoseconds = Int32(exactly: ((timeIntervalSince1970 - floored) * 1_000_000_000).rounded(.down))
            else { throw .overflow }
            return .timestamp(try Time.Instant(secondsSinceUnixEpoch: seconds, nanosecondFraction: nanoseconds))
        } catch {
            return .invalid(ISO.`9075`.`2`.Value.Failure(error))
        }
    }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let instant = try Time.Instant(decoder: &decoder)
        self.init(
            timeIntervalSince1970: Double(instant.seconds) + Double(instant.nanoseconds) / 1_000_000_000
        )
    }
}
