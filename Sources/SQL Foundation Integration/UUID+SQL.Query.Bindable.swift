public import Foundation
public import ISO_9075_Foundation
import IETF_RFC_4122
public import SQL

extension UUID: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .uuid(IETF.RFC.`4122`.UUID(bytes: uuid)) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(uuid: try IETF.RFC.`4122`.UUID(decoder: &decoder).bytes)
    }
}
