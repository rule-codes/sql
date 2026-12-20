import SQL
import SQL_Macros
import Time_Test_Support

extension Laws {
    @Table("sql_execution_laws_stamps")
    struct Stamp: Equatable, Sendable {
        let id: Int
        @Column(as: Time.Instant.Offset<Time.Epoch.Unix, Time.Second>.self)
        var count: Time.Instant
        @Column(as: Time.Instant.Text.self)
        var text: Time.Instant
    }
}
