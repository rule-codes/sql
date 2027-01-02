import Byte_Test_Support
import IETF_RFC_9562_Test_Support
public import SQL
import Time_Test_Support

extension Laws {
    public static let decoded = Stored(values: [
        .int(7), .null, .text("a"), .null, .double(1.5), .null, .int(0), .int(1), .null,
        .blob([Byte](bitPatterns: [0x00, 0xFF])), .null, .timestamp(instant(60)), .null, .uuid(reference), .null, .int(9), .int(-1),
    ])

    static let reference = IETF.RFC.`9562`.UUID(fixture: "0190b8a4-8a4e-7d2e-9f1c-3b2a1d0e4f5a")

    public static func decoder<Decoder: SQL.Query.Decoder & ~Escapable>(_ decoder: inout Decoder) -> [Violation] {
        let collector = Collector()
        do throws(SQL.Query.Decoding.Error) {
            collector.expect("a decoder reads an integer", try decoder.decode(Int64.self), 7)
            collector.expect("a decoder reads a null integer as none, and goes on", try decoder.decode(Int64.self), nil)
            collector.expect("a decoder reads a text", try decoder.decode(String.self), "a")
            collector.expect("a decoder reads a null text as none, and goes on", try decoder.decode(String.self), nil)
            collector.expect("a decoder reads a double", try decoder.decode(Double.self), 1.5)
            collector.expect("a decoder reads a null double as none, and goes on", try decoder.decode(Double.self), nil)
            collector.expect("a decoder reads zero as false", try decoder.decode(Bool.self), false)
            collector.expect("a decoder reads one as true", try decoder.decode(Bool.self), true)
            collector.expect("a decoder reads a null truth as none, and goes on", try decoder.decode(Bool.self), nil)
            collector.expect("a decoder reads bytes", try decoder.decode([Byte].self), [Byte](bitPatterns: [0x00, 0xFF]))
            collector.expect("a decoder reads null bytes as none, and goes on", try decoder.decode([Byte].self), nil)
            collector.expect("a decoder reads an instant", try decoder.decode(Time.Instant.self), instant(60))
            collector.expect("a decoder reads a null instant as none, and goes on", try decoder.decode(Time.Instant.self), nil)
            collector.expect("a decoder reads a UUID", try decoder.decode(IETF.RFC.`9562`.UUID.self), reference)
            collector.expect("a decoder reads a null UUID as none, and goes on", try decoder.decode(IETF.RFC.`9562`.UUID.self), nil)
            collector.expect("a decoder reads an integer without a sign", try decoder.decode(UInt64.self), 9)
        } catch {
            collector.record("a decoder reads the columns of a row in their order", expected: "no error", actual: "\(error)")
            return collector.violations
        }
        do throws(SQL.Query.Decoding.Error) {
            let read = try decoder.decode(UInt64.self)
            collector.record("a decoder refuses a negative integer as one without a sign", expected: "an error", actual: read.map { "\($0)" } ?? "none")
        } catch {}
        return collector.violations
    }

    public static func decoding<Value: SQL.Query.Decodable & Equatable>(_ value: Value, from stored: [ISO.`9075`.`2`.Value]) -> [Violation] {
        let collector = Collector()
        read(value, from: stored, collector)
        return collector.violations
    }

    public static func missing<Value: SQL.Query.Decodable>(_: Value.Type, columns: Cardinal = 1) -> Bool {
        var decoder = SQL.Query.Decoding.Row(row: Stored(values: Array(repeating: .null, count: Int(clamping: columns))))
        do throws(SQL.Query.Decoding.Error) {
            _ = try Value(decoder: &decoder)
            return false
        } catch {
            return error == .missingRequiredColumn
        }
    }

    public static func representation<Value: SQL.Query.Representable>(_: Value.Type, of output: Value.QueryOutput) -> Bool
    where Value.QueryOutput: Equatable {
        Value(output: output).output == output
    }

    public static func binding<Value: SQL.Query.Bindable>(_ value: Value) -> [Violation] where Value.QueryOutput: Equatable {
        let collector = Collector()
        collector.expect("a value is written as the one parameter it binds", bound(in: value.fragment), value.parameter == .null ? [] : [value.parameter])
        var decoder = SQL.Query.Decoding.Row(row: Stored(values: [value.parameter]))
        do throws(SQL.Query.Decoding.Error) {
            collector.expect("a value comes back from the parameter it binds", try Value(decoder: &decoder).output, value.output)
        } catch {
            collector.record("a value comes back from the parameter it binds", expected: "\(value.output)", actual: "\(error)")
        }
        return collector.violations
    }

    static func read<Value: SQL.Query.Decodable & Equatable>(_ value: Value, from stored: [ISO.`9075`.`2`.Value], _ collector: Collector) {
        var decoder = SQL.Query.Decoding.Row(row: Stored(values: stored + [.int(7)]))
        do throws(SQL.Query.Decoding.Error) {
            collector.expect("a value is read from the columns that hold it", try Value(decoder: &decoder), value)
            collector.expect("a value reads its own columns and no other", try decoder.decode(Int64.self), 7)
        } catch {
            collector.record("a value is read from the columns that hold it", expected: "\(value)", actual: "\(error)")
        }
    }
}
