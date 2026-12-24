import Byte
public import Foundation
public import ISO_9075_2
public import SQL

extension Data: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .blob(map(Byte.init(bitPattern:))) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(try [Byte](decoder: &decoder).map(\.bitPattern))
    }
}
