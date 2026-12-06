import ISO_9075

public struct _ExcludedName: SQL.Alias {}

extension _ExcludedName {
    public static var name: String { "excluded" }
}
