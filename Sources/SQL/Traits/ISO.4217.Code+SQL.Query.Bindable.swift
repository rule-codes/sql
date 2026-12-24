#if ISO_4217
    public import ISO_4217
    public import ISO_9075_2

    extension ISO.`4217`.Code: SQL.Query.Bindable {
        public var parameter: ISO.`9075`.`2`.Value { description.parameter }
    }

    extension ISO.`4217`.Code: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            let text = try String(decoder: &decoder)
            do throws(ISO.`4217`.Code.Error) {
                self = try ISO.`4217`.Code(text)
            } catch {
                throw .dataCorrupted("\(text) as \(ISO.`4217`.Code.self)")
            }
        }
    }

    extension ISO.`4217`.Code: SQL.Query.Representable {}
#endif
