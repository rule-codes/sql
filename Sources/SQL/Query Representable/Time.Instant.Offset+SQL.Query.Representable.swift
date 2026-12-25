public import ISO_9075_2
public import Time

extension Time.Instant.Offset: SQL.Query.Representable {
    public var output: Time.Instant { instant }

    public init(output: Time.Instant) {
        self.init(output)
    }
}

extension Time.Instant.Offset: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value {
        do throws(Time.Instant.Error) {
            return .int(try value)
        } catch {
            #if hasFeature(Embedded)
                _ = error
                return .invalid(ISO.`9075`.`2`.Value.Failure("an instant that has no count since its epoch"))
            #else
                return .invalid(ISO.`9075`.`2`.Value.Failure(error))
            #endif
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
