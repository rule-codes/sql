import ISO_9075_Foundation

public struct _ExcludedName: SQL.Alias {}

extension _ExcludedName {
    public static var name: String { "excluded" }
}
