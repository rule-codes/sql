import Byte_Test_Support
import IETF_RFC_4122_Test_Support
import SQL
import SQL_Macros
import Time_Test_Support

extension Laws {
    @Table("sql_execution_laws_samples")
    struct Sample: Equatable, Sendable {
        let id: Int
        var name: String
        var ratio: Double
        var flag: Bool
        var note: String?
        var bytes: [Byte]
        var at: Time.Instant
        var reference: IETF.RFC.`4122`.UUID
    }
}
