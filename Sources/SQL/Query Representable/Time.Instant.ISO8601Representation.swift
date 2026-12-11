public import ISO_9075
public import Time

extension Time.Instant {
    public struct ISO8601Representation: SQL.Query.Representable, Sendable {
        public var queryOutput: Time.Instant

        public init(queryOutput: Time.Instant) {
            self.queryOutput = queryOutput
        }
    }
}

extension Time.Instant.ISO8601Representation: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        do throws(ISO.`9075`.Value.Failure) {
            return .text(try ISO.`9075`.Literal.timestamp(queryOutput))
        } catch {
            return .invalid(error)
        }
    }
}

extension Time.Instant.ISO8601Representation: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let text = try decoder.decode(String.self) else { throw .missingRequiredColumn }
        do throws(ISO.`9075`.Value.Failure) {
            self.init(queryOutput: try ISO.`9075`.Literal.instant(text))
        } catch {
            throw .dataCorrupted("\(text) as a timestamp")
        }
    }
}
