#if IETF_RFC_3986
    public import IETF_RFC_3986
    public import ISO_9075

    extension IETF.RFC.`3986`.URI: SQL.Query.Bindable {
        public var queryBinding: ISO.`9075`.Value { description.queryBinding }
    }

    extension IETF.RFC.`3986`.URI: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            let text = try String(decoder: &decoder)
            do throws(IETF.RFC.`3986`.Error) {
                self = try IETF.RFC.`3986`.URI(text)
            } catch {
                throw .dataCorrupted("\(text) as \(IETF.RFC.`3986`.URI.self)")
            }
        }
    }

    extension IETF.RFC.`3986`.URI: SQL.Query.Representable {}
#endif
