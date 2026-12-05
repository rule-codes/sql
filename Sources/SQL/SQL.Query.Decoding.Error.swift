import Byte
import IETF_RFC_4122
import Time

extension SQL.Query.Decoding {
    public enum Error: Swift.Error, Hashable, Sendable {
        case missingRequiredColumn
        case typeMismatch(expected: String)
        case dataCorrupted(String)
        case overflow(String)
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Decoding.Error")
    public typealias QueryDecodingError = SQL.Query.Decoding.Error
}
