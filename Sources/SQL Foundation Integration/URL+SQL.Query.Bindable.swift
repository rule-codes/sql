public import Foundation
public import ISO_9075_Foundation
public import SQL

extension URL: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .text(absoluteString) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let string = try String(decoder: &decoder)
        guard let url = Self(string: string) else { throw .dataCorrupted("\(string) as URL") }
        self = url
    }
}
