public import ISO_9075_Call_Level_Interface
public import SQL

extension SQL.Migrator {
    public enum Error: Swift.Error, Hashable, Sendable {
        case database(ISO.`9075`.Error)
        case migration(name: String, ISO.`9075`.Error)
        case duplicate(name: String)
        case missing(name: String)
    }
}
