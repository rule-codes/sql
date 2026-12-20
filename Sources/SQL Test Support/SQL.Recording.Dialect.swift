public import SQL
internal import Synchronization

extension SQL.Recording {
    public struct Dialect: ISO.`9075`.Dialect {}
}

extension SQL.Recording.Dialect {
    public func placeholder(_ offset: Int) -> String { "$\(offset)" }
}
