public import SQL
internal import Synchronization

extension SQL.Recording {
    public struct Dialect: ISO.`9075`.`2`.Dialect {}
}

extension SQL.Recording.Dialect {
    public func placeholder(_ position: Ordinal) -> String { "$\(position)" }
}
