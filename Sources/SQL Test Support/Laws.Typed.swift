import Byte
import ISO_9075_Call_Level_Interface
import IETF_RFC_4122
import SQL
import SQL_Macros
import Time

extension Laws {
    struct Typed: Equatable {
        let bytes: [Byte]
        let at: Time.Instant
        let reference: IETF.RFC.`4122`.UUID
    }
}
