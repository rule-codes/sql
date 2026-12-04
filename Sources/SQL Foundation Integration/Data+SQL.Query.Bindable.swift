import Byte
public import Foundation
public import ISO_9075_Foundation
public import SQL

extension Data: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .blob(map(Byte.init(bitPattern:))) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(try [Byte](decoder: &decoder).map(\.bitPattern))
    }
}
