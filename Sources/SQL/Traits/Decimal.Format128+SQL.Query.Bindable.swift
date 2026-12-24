#if Decimal
    public import Decimal
    public import ISO_9075_2

    extension Decimal.Format128: SQL.Query.Bindable {
        public var parameter: ISO.`9075`.`2`.Value {
            var bytes: [UInt8] = []
            text.render(appending: &bytes, notation: .plain)
            return String(decoding: bytes, as: UTF8.self).parameter
        }
    }

    extension Decimal.Format128: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            let text = try String(decoder: &decoder)
            do throws(Decimal.Error) {
                self = try Decimal.Format128.text(text.utf8.span)
            } catch {
                throw .dataCorrupted("\(text) as \(Decimal.Format128.self)")
            }
        }
    }

    extension Decimal.Format128: SQL.Query.Representable {}
#endif
