#if NIST_FIPS_180_4
    public import ISO_9075
    public import NIST_FIPS_180_4

    extension NIST.FIPS.`180`.`4`.Digest: SQL.Query.Bindable {
        public var parameter: ISO.`9075`.Value { hex.parameter }
    }

    extension NIST.FIPS.`180`.`4`.Digest: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            let text = try String(decoder: &decoder)
            guard let digest = Self(hex: text) else {
                throw .dataCorrupted("\(text) as \(Self.self)")
            }
            self = digest
        }
    }

    extension NIST.FIPS.`180`.`4`.Digest: SQL.Query.Representable {}
#endif
