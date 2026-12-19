public import ISO_9075
public import Time

extension Time.Instant.Offset: SQL.Query.Representable {
    public var queryOutput: Time.Instant { instant }

    public init(queryOutput: Time.Instant) {
        self.init(queryOutput)
    }
}

extension Time.Instant.Offset: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        do throws(Time.Instant.Error) {
            return .int(try value)
        } catch {
            return .invalid(ISO.`9075`.Value.Failure(error))
        }
    }
}

extension Time.Instant.Offset: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let value = try Int64(decoder: &decoder)
        do throws(Time.Instant.Error) {
            try self.init(value)
        } catch {
            throw .dataCorrupted("\(value) as a count since an epoch")
        }
    }
}
