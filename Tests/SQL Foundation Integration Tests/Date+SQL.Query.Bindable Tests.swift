import Foundation
import ISO_9075_2
import SQL
import SQL_Foundation_Integration
import SQL_Test_Support
import Testing
import Time

private func row(_ value: ISO.`9075`.`2`.Value) -> SQL.Query.Decoding.Row<SQL.Row> {
    SQL.Query.Decoding.Row(row: SQL.Row(["value": value]))
}

@Suite struct `Date+SQL.Query.Bindable Tests` {
    @Test(arguments: [0, 1.5, -1.25, 1_800_000_000.5]) func `a date is stored as an instant and reads back`(seconds: Double) throws {
        let date = Date(timeIntervalSince1970: seconds)
        var stored = row(date.parameter)
        #expect(try Date(decoder: &stored) == date)
    }

    @Test func `the fraction of a date before 1970 counts up from its second`() {
        guard case .timestamp(let instant) = Date(timeIntervalSince1970: -1.25).parameter else {
            Issue.record("not a timestamp")
            return
        }
        #expect(instant.seconds == -2)
        #expect(instant.nanoseconds == 750_000_000)
    }

    @Test(arguments: [Double.infinity, -.infinity, .nan, 0x1p63, -0x1.8p63]) func `a date that no instant holds makes a value that is refused`(seconds: Double) {
        #expect(Date(timeIntervalSince1970: seconds).parameter == .invalid(ISO.`9075`.`2`.Value.Failure("overflow")))
    }

    @Test func `the first and the last second that an instant holds are stored`() {
        for seconds in [-0x1p63, 0x1p63.nextDown] {
            #expect(Date(timeIntervalSince1970: seconds).parameter == .timestamp(Time.Instant(secondsSinceUnixEpoch: Int64(seconds))))
        }
    }
}
