public import Byte
public import ISO_9075_Call_Level_Interface
public import RFC_4122
public import Time

extension SQL {
    /// Decodes the columns of one row, in order.
    ///
    /// Over a row that its connection lends, the decoder is not escapable either: it cannot be kept past the row. Over a
    /// row that owns its values it is an ordinary value.
    public struct QueryRowDecoder<Row: ISO.`9075`.Row & ~Escapable>: SQL.QueryDecoder, ~Escapable {
        @usableFromInline let row: Row
        @usableFromInline var index = 0

        @inlinable
        @_lifetime(copy row)
        public init(row: Row) {
            self.row = row
        }

        @inlinable
        @usableFromInline
        mutating func next<Value>(
            _ convert: (ISO.`9075`.Value) throws(SQL.QueryDecodingError) -> Value?
        ) throws(SQL.QueryDecodingError) -> Value? {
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
        public mutating func decode(_ columnType: [Byte].Type) throws(SQL.QueryDecodingError) -> [Byte]? {
            try next { value in
                switch value {
                case .blob(let bytes), .json(let bytes): bytes
                case .text(let text): text.utf8.map(Byte.init(bitPattern:))
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: Double.Type) throws(SQL.QueryDecodingError) -> Double? {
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
        public mutating func decode(_ columnType: Int64.Type) throws(SQL.QueryDecodingError) -> Int64? {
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
        public mutating func decode(_ columnType: UInt64.Type) throws(SQL.QueryDecodingError) -> UInt64? {
            try decode(Int64.self).map { value throws(SQL.QueryDecodingError) in
                guard let unsigned = UInt64(exactly: value) else { throw .overflow("\(value) as UInt64") }
                return unsigned
            }
        }

        @inlinable
        public mutating func decode(_ columnType: String.Type) throws(SQL.QueryDecodingError) -> String? {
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
        public mutating func decode(_ columnType: Bool.Type) throws(SQL.QueryDecodingError) -> Bool? {
            try next { value in
                switch value {
                case .bool(let bool): bool
                case .int(let int): int != 0
                default: nil
                }
            }
        }

        @inlinable
        public mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.QueryDecodingError) -> Time.Instant? {
            try next { value throws(SQL.QueryDecodingError) in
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
        public mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.QueryDecodingError) -> IETF.RFC.`4122`.UUID? {
            try next { value throws(SQL.QueryDecodingError) in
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

extension SQL.QueryRowDecoder: Escapable where Row: Escapable {}
