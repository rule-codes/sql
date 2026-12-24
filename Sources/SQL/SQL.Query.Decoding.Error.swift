import Byte
import IETF_RFC_9562
import Time

extension SQL.Query.Decoding {
    public enum Error: Swift.Error, Hashable, Sendable {
        case missingRequiredColumn
        case typeMismatch(expected: String)
        case dataCorrupted(String)
        case overflow(String)
    }
}
