public import Foundation
import IETF_RFC_9562
public import ISO_9075_2
public import SQL

extension UUID: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .uuid(IETF.RFC.`9562`.UUID(bytes: uuid)) }

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(uuid: try IETF.RFC.`9562`.UUID(decoder: &decoder).bytes)
    }
}
