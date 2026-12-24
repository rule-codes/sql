import Byte_Test_Support
import IETF_RFC_9562_Test_Support
import SQL
import SQL_Macros
import Time_Test_Support

extension Laws {
    struct Typed: Equatable {
        let bytes: [Byte]
        let at: Time.Instant
        let reference: IETF.RFC.`9562`.UUID
    }
}
