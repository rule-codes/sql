public import ISO_9075_3
public import SQL

extension SQL.Migrator {
    public enum Error: Swift.Error, Hashable, Sendable {
        case database(ISO.`9075`.`3`.Error)
        case migration(name: String, ISO.`9075`.`3`.Error)
        case duplicate(name: String)
        case missing(name: String)
    }
}
