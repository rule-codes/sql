#if ISO_639
    public import ISO_639
    public import ISO_9075

    extension ISO.`639`.Alpha2: SQL.Query.Bindable {
        public var queryBinding: ISO.`9075`.Value { value.queryBinding }
    }

    extension ISO.`639`.Alpha2: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            let text = try String(decoder: &decoder)
            do throws(ISO.`639`.Alpha2.Error) {
                self = try ISO.`639`.Alpha2(text)
            } catch {
                throw .dataCorrupted("\(text) as \(ISO.`639`.Alpha2.self)")
            }
        }
    }

    extension ISO.`639`.Alpha2: SQL.Query.Representable {}
#endif
