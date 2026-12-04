import Byte_Test_Support
import ISO_9075_Call_Level_Interface
import RFC_4122
import SQL
import SQL_Macros
import Time_Test_Support

extension Laws {
    struct Typed: Equatable {
        let bytes: [Byte]
        let at: Time.Instant
        let reference: IETF.RFC.`4122`.UUID
    }
}
