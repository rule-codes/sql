public import Byte
public import ISO_9075_Call_Level_Interface
public import RFC_4122
public import Time

extension SQL.Query.Decoding {
    /// Decodes the columns of one row, in order.
    ///
    /// Over a row that its connection lends, the decoder is not escapable either: it cannot be kept past the row. Over a
    /// row that owns its values it is an ordinary value.
    public struct Row<Source: ISO.`9075`.Row & ~Escapable>: SQL.Query.Decoder, ~Escapable {
        @usableFromInline let row: Source
        @usableFromInline var index = 0

        @inlinable
        @_lifetime(copy row)
        public init(row: Source) {
            self.row = row
        }

        @inlinable
        mutating func next<Value>(
            _ convert: (ISO.`9075`.Value) throws(SQL.Query.Decoding.Error) -> Value?
        ) throws(SQL.Query.Decoding.Error) -> Value? {
            defer { index += 1 }
            let value: ISO.`9075`.Value
            do throws(ISO.`9075`.Error) {
                value = try row.value(at: index)
            } catch {
                throw .dataCorrupted("\(error)")
            }
            guard value != .null else { return nil }
            guard let converted = try convert(value) else {
                throw .typeMismatch(expected: "\(Value.self) in column \(index), found \(value)")
            }
            return converted
        }

        @inlinable
        public mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? {
            try next { value in
                switch value {
                case .blob(let bytes), .json(let bytes): bytes
                case .text(let text): text.utf8.map(Byte.init(bitPattern:))
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? {
            try next { value in
                switch value {
                case .double(let double): double
                case .int(let int): Double(int)
                case .decimal(let digits): Double(digits)
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? {
            try next { value in
                switch value {
                case .int(let int): int
                case .bool(let bool): bool ? 1 : 0
                case .decimal(let digits): Int64(digits)
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64? {
            try decode(Int64.self).map { value throws(SQL.Query.Decoding.Error) in
                guard let unsigned = UInt64(exactly: value) else { throw .overflow("\(value) as UInt64") }
                return unsigned
            }
        }

        @inlinable
        public mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String? {
            try next { value in
                switch value {
                case .text(let text), .decimal(let text): text
                case .json(let bytes): String(decoding: bytes.map(\.underlying), as: UTF8.self)
                case .uuid(let uuid): String(uuid).lowercased()
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool? {
            try next { value in
                switch value {
                case .bool(let bool): bool
                case .int(let int): int != 0
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? {
            try next { value throws(SQL.Query.Decoding.Error) in
                switch value {
                case .timestamp(let instant):
                    return instant

                case .text(let text):
                    do throws(ISO.`9075`.Value.Failure) {
                        return try ISO.`9075`.Literal.instant(text)
                    } catch {
                        throw .dataCorrupted("\(error)")
                    }

                default:
                    return nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`4122`.UUID? {
            try next { value throws(SQL.Query.Decoding.Error) in
                switch value {
                case .uuid(let uuid):
                    return uuid

                case .text(let text):
                    do throws(IETF.RFC.`4122`.UUID.Error) {
                        return try IETF.RFC.`4122`.UUID(text)
                    } catch {
                        throw .dataCorrupted("\(error)")
                    }

                default:
                    return nil
                }
            }
        }
    }
}

extension SQL.Query.Decoding.Row: Escapable where Source: Escapable {}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Decoding.Row")
    public typealias QueryRowDecoder<Source: ISO.`9075`.Row & ~Escapable> = SQL.Query.Decoding.Row<Source>
}
