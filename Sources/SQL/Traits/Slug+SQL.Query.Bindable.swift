#if Slug
    public import ISO_9075_2
    public import Slug

    extension Slug: SQL.Query.Bindable {
        public var parameter: ISO.`9075`.`2`.Value { description.parameter }
    }

    extension Slug: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            let text = try String(decoder: &decoder)
            guard let slug = Slug(text) else {
                throw .dataCorrupted("\(text) as \(Slug.self)")
            }
            self = slug
        }
    }

    extension Slug: SQL.Query.Representable {}
#endif
