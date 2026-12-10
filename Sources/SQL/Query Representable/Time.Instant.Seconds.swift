public import ISO_9075
public import Time

extension Time.Instant {
    public struct Seconds: SQL.Query.Representable, Hashable, Sendable {
        public var queryOutput: Time.Instant

        public init(queryOutput: Time.Instant) {
            self.queryOutput = queryOutput
        }
    }
}

extension Time.Instant.Seconds: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        .int(queryOutput.seconds)
    }
}

extension Time.Instant.Seconds: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(queryOutput: Time.Instant(secondsSinceUnixEpoch: try Int64(decoder: &decoder)))
    }
}
